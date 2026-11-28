import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

const _repository = '/tiltozavr2545/mark_it_down_UI';
const _timeout = Duration(seconds: 30);
const _redirectStatuses = {301, 302, 303, 307, 308};
const _githubHosts = {
  'github.com',
  'release-assets.githubusercontent.com',
  'objects.githubusercontent.com',
};
const _modelHosts = {
  'huggingface.co',
  'cas-bridge.xethub.hf.co',
  '.cdn.hf.co', // Regional Hugging Face delivery hosts.
  'cdn-lfs.huggingface.co',
  'cdn-lfs-us-1.huggingface.co',
  'cdn-lfs-eu-1.huggingface.co',
};
final _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');
final _versionPattern = RegExp(r'^(\d+)\.(\d+)\.(\d+)$');

enum UpdateTarget {
  windows('windows-x64-setup.exe'),
  android('android-arm64.apk'),
  macIntel('macos-x64.dmg'),
  macAppleSilicon('macos-arm64.dmg');

  final String suffix;
  const UpdateTarget(this.suffix);
}

class PublishedUpdate {
  final String version;
  final String fileName;
  final _DownloadAsset _asset;

  int get size => _asset.size;
  Uri get downloadUri => _asset.url;

  PublishedUpdate._(this.version, this.fileName, this._asset);

  /// Reads stable release metadata. The versioned asset must match the
  /// release workflow's naming and have a GitHub-provided SHA-256 digest.
  static PublishedUpdate? fromRelease(
    Object? json,
    String installedVersion,
    UpdateTarget target,
  ) {
    if (json is! Map ||
        json['draft'] != false ||
        json['prerelease'] != false ||
        json['tag_name'] is! String) {
      throw const FormatException('Invalid stable release');
    }
    final tag = json['tag_name'] as String;
    if (!tag.startsWith('v')) {
      throw const FormatException('Invalid release tag');
    }
    final version = tag.substring(1);
    final latest = _versionParts(version);
    final installed = _versionParts(installedVersion);
    for (var i = 0; i < latest.length; i++) {
      if (latest[i] < installed[i]) return null;
      if (latest[i] > installed[i]) break;
      if (i == latest.length - 1) return null;
    }
    final fileName = 'markitdown_ui-$version-${target.suffix}';
    final url = Uri.https(
      'github.com',
      '$_repository/releases/download/$tag/$fileName',
    );
    final assets = json['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is! Map ||
            asset['name'] != fileName ||
            asset['browser_download_url'] != url.toString() ||
            asset['state'] != 'uploaded') {
          continue;
        }
        final digest = asset['digest'];
        final size = asset['size'];
        if (digest is String &&
            digest.startsWith('sha256:') &&
            size is int &&
            size > 0) {
          final hash = digest.substring(7);
          if (_sha256Pattern.hasMatch(hash)) {
            return PublishedUpdate._(
              version,
              fileName,
              _DownloadAsset(url, size, hash, _githubHosts),
            );
          }
        }
      }
    }
    throw const FormatException('No verified installer for this platform');
  }
}

List<int> _versionParts(String version) {
  final match = _versionPattern.firstMatch(version);
  if (match == null) throw const FormatException('Invalid version number');
  return [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
}

/// Optional model pinned by the running build's local assets.
class WhisperModelDownload {
  final String engineVersion;
  final String fileName;
  final _DownloadAsset _asset;

  int get size => _asset.size;
  String get sha256 => _asset.sha256;

  WhisperModelDownload.fromManifest(Map<String, dynamic> json)
    : engineVersion = json['engine'] as String,
      fileName = json['file'] as String,
      _asset = _modelAsset(json);

  static _DownloadAsset _modelAsset(Map<String, dynamic> json) {
    final engine = json['engine'] as String;
    final revision = json['revision'] as String;
    final file = json['file'] as String;
    final size = json['size'] as int;
    final hash = json['sha256'] as String;
    if (!_versionPattern.hasMatch(engine) ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(revision) ||
        !RegExp(r'^ggml-[a-z0-9_-]+\.bin$').hasMatch(file) ||
        size <= 0 ||
        !_sha256Pattern.hasMatch(hash)) {
      throw const FormatException('Invalid model manifest');
    }
    return _DownloadAsset(
      Uri.https(
        'huggingface.co',
        '/ggerganov/whisper.cpp/resolve/$revision/$file',
      ),
      size,
      hash,
      _modelHosts,
    );
  }
}

class _DownloadAsset {
  final Uri url;
  final int size;
  final String sha256;
  final Set<String> allowedHosts;
  const _DownloadAsset(this.url, this.size, this.sha256, this.allowedHosts);
}

/// A user-triggered request to a fixed product endpoint. Closing the request
/// cancels any active transfer. Files become visible only after verification.
class DownloadRequest {
  final _client = HttpClient()
    ..connectionTimeout = _timeout
    ..autoUncompress = false
    ..userAgent = 'MarkItDown-UI';
  bool _closed = false;

  Future<PublishedUpdate?> checkUpdate(
    String installedVersion,
    UpdateTarget target,
  ) async {
    final response = await _get(
      Uri.https('api.github.com', '/repos$_repository/releases/latest'),
      const {'api.github.com'},
      accept: 'application/vnd.github+json',
    );
    final bytes = <int>[];
    await for (final chunk in response.timeout(_timeout)) {
      if (bytes.length + chunk.length > 1024 * 1024) {
        throw const FormatException('Release metadata is too large');
      }
      bytes.addAll(chunk);
    }
    return PublishedUpdate.fromRelease(
      jsonDecode(utf8.decode(bytes)),
      installedVersion,
      target,
    );
  }

  Future<File> downloadUpdate(
    PublishedUpdate update,
    File target, {
    required void Function(double) onProgress,
  }) => _download(update._asset, target, onProgress);

  Future<File> downloadModel(
    WhisperModelDownload model,
    File target, {
    required void Function(double) onProgress,
  }) => _download(model._asset, target, onProgress);

  Future<File> _download(
    _DownloadAsset asset,
    File target,
    void Function(double) onProgress,
  ) async {
    _ensureOpen();
    if (await target.exists() && await target.length() == asset.size) {
      final existing = await sha256.bind(target.openRead()).single;
      _ensureOpen();
      if (existing.toString() == asset.sha256) return target;
    }
    await target.parent.create(recursive: true);
    final staging = await target.parent.createTemp('.download-');
    try {
      final response = await _get(asset.url, asset.allowedHosts);
      if (response.contentLength >= 0 && response.contentLength != asset.size) {
        throw const FormatException('Unexpected download size');
      }
      final partial = File.fromUri(staging.uri.resolve('payload'));
      final output = await partial.open(mode: FileMode.write);
      var received = 0;
      final Digest digest;
      try {
        digest = await sha256
            .bind(
              response.timeout(_timeout).asyncMap((chunk) async {
                _ensureOpen();
                received += chunk.length;
                if (received > asset.size) {
                  throw const FormatException(
                    'Download exceeded its declared size',
                  );
                }
                await output.writeFrom(chunk);
                onProgress(received / asset.size);
                return chunk;
              }),
            )
            .single;
        await output.flush();
      } finally {
        await output.close();
      }
      _ensureOpen();
      if (received != asset.size || digest.toString() != asset.sha256) {
        throw const FormatException('Download failed integrity verification');
      }
      return await partial.rename(target.path);
    } finally {
      await staging.delete(recursive: true);
    }
  }

  Future<HttpClientResponse> _get(
    Uri url,
    Set<String> allowedHosts, {
    String? accept,
  }) async {
    for (var i = 0; i < 6; i++) {
      _ensureOpen();
      final hostAllowed = allowedHosts.any(
        (host) =>
            host == url.host ||
            (host.startsWith('.') && url.host.endsWith(host)),
      );
      if (url.scheme != 'https' ||
          !hostAllowed ||
          url.port != 443 ||
          url.userInfo.isNotEmpty) {
        throw const FormatException('Unexpected product download host');
      }
      final request = await _client.getUrl(url).timeout(_timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      if (accept != null) request.headers.set(HttpHeaders.acceptHeader, accept);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode == HttpStatus.ok) return response;
      final location = response.headers.value(HttpHeaders.locationHeader);
      if (!_redirectStatuses.contains(response.statusCode) ||
          location == null) {
        throw HttpException('HTTP ${response.statusCode}', uri: url);
      }
      await response.drain<void>().timeout(_timeout);
      url = url.resolve(location);
    }
    throw const FormatException('Too many product download redirects');
  }

  void _ensureOpen() {
    if (_closed) throw const HttpException('Download cancelled');
  }

  void close() {
    _closed = true;
    _client.close(force: true);
  }
}
