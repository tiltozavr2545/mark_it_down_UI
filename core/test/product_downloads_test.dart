import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:markitdown_core/markitdown_core.dart';
import 'package:test/test.dart';

const _repository = 'https://github.com/tiltozavr2545/mark_it_down_UI';
final _payload = utf8.encode('verified package');
final _digest = sha256.convert(_payload).toString();

Map<String, Object> _release(
  UpdateTarget target, {
  String version = '0.12.0',
  String? url,
  String? digest,
}) {
  final name = 'markitdown_ui-$version-${target.suffix}';
  return {
    'tag_name': 'v$version',
    'draft': false,
    'prerelease': false,
    'assets': [
      {
        'name': name,
        'state': 'uploaded',
        'browser_download_url':
            url ?? '$_repository/releases/download/v$version/$name',
        'size': _payload.length,
        'digest': digest ?? 'sha256:$_digest',
      },
    ],
  };
}

void main() {
  test('compares numeric versions and selects the exact platform asset', () {
    final release = _release(UpdateTarget.android);
    final update = PublishedUpdate.fromRelease(
      release,
      '0.9.9',
      UpdateTarget.android,
    )!;
    expect(update.version, '0.12.0');
    expect(
      update.downloadUri.toString(),
      endsWith('/v0.12.0/${update.fileName}'),
    );
    for (final installed in ['0.12.0', '0.12.1', '1.0.0']) {
      expect(
        PublishedUpdate.fromRelease(release, installed, UpdateTarget.android),
        isNull,
      );
    }
    expect(
      () => PublishedUpdate.fromRelease(release, '0.9.9', UpdateTarget.windows),
      throwsFormatException,
    );
  });

  test('rejects a mismatched installer URL or missing digest', () {
    for (final release in [
      _release(UpdateTarget.windows, url: 'https://example.com/setup.exe'),
      _release(UpdateTarget.windows, digest: ''),
    ]) {
      expect(
        () =>
            PublishedUpdate.fromRelease(release, '0.9.9', UpdateTarget.windows),
        throwsFormatException,
      );
    }
  });

  test(
    'installs a download only after streaming size and digest validation',
    () async {
      final dir = await Directory.systemTemp.createTemp(
        'markitdown-download-test-',
      );
      addTearDown(() => dir.delete(recursive: true));
      final target = File.fromUri(dir.uri.resolve('setup.exe'));
      final client = _Client();
      final request = HttpOverrides.runZoned(
        DownloadRequest.new,
        createHttpClient: (_) => client,
      );
      addTearDown(request.close);
      final update = PublishedUpdate.fromRelease(
        _release(UpdateTarget.windows),
        '0.9.9',
        UpdateTarget.windows,
      )!;

      client.payload = List.filled(_payload.length, 0);
      await expectLater(
        request.downloadUpdate(update, target, onProgress: (_) {}),
        throwsFormatException,
      );
      expect(await dir.list().toList(), isEmpty);

      client.payload = _payload;
      final progress = <double>[];
      await request.downloadUpdate(update, target, onProgress: progress.add);
      expect(await target.readAsBytes(), _payload);
      expect(progress.last, 1);
      expect(await dir.list().length, 1);

      await request.downloadUpdate(update, target, onProgress: (_) {});
      expect(client.requests, 2);
    },
  );

  test('follows a regional Hugging Face model download redirect', () async {
    final dir = await Directory.systemTemp.createTemp('markitdown-model-test-');
    addTearDown(() => dir.delete(recursive: true));
    final target = File.fromUri(dir.uri.resolve('model.bin'));
    final client = _Client()
      ..payload = _payload
      ..redirectLocation = 'https://us.aws.cdn.hf.co/asset';
    final request = HttpOverrides.runZoned(
      DownloadRequest.new,
      createHttpClient: (_) => client,
    );
    addTearDown(request.close);
    final model = WhisperModelDownload.fromManifest({
      'engine': '1.9.6',
      'file': 'ggml-medium-q5_0.bin',
      'revision': '5359861c739e955e79d9a303bcbc70fb988958b1',
      'size': _payload.length,
      'sha256': _digest,
    });

    await request.downloadModel(model, target, onProgress: (_) {});
    expect(await target.readAsBytes(), _payload);
    expect(client.requests, 2);
  });
}

class _Client implements HttpClient {
  late List<int> payload;
  int requests = 0;
  String? redirectLocation;

  @override
  set connectionTimeout(Duration? value) {}
  @override
  set autoUncompress(bool value) {}
  @override
  set userAgent(String? value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requests++;
    return _Request(
      requests == 1 && redirectLocation != null
          ? _Response(const [], redirectLocation: redirectLocation)
          : _Response(payload),
    );
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request implements HttpClientRequest {
  final HttpClientResponse response;

  _Request(this.response);

  @override
  set followRedirects(bool value) {}
  @override
  HttpHeaders get headers => _Headers();

  @override
  Future<HttpClientResponse> close() async => response;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Headers implements HttpHeaders {
  final String? redirectLocation;

  _Headers([this.redirectLocation]);

  @override
  String? value(String name) =>
      name == HttpHeaders.locationHeader ? redirectLocation : null;

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  final List<int> payload;
  final String? redirectLocation;

  _Response(this.payload, {this.redirectLocation});

  @override
  int get statusCode =>
      redirectLocation == null ? HttpStatus.ok : HttpStatus.found;
  @override
  HttpHeaders get headers => _Headers(redirectLocation);
  @override
  int get contentLength => payload.length;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(payload).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
