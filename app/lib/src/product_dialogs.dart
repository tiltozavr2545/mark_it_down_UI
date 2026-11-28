import 'dart:ffi';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:markitdown_core/markitdown_core.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../l10n/generated/app_localizations.dart';
import 'conversion/speech_data.dart';

const _updateChannel = MethodChannel('markitdown_ui/update');

UpdateTarget? get _updateTarget => switch (Abi.current()) {
  Abi.windowsX64 => UpdateTarget.windows,
  Abi.androidArm64 => UpdateTarget.android,
  Abi.macosX64 => UpdateTarget.macIntel,
  Abi.macosArm64 => UpdateTarget.macAppleSilicon,
  _ => null,
};

void showUpdates(BuildContext context) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const _UpdateDialog(),
  );
}

void showSpeechModels(BuildContext context) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const _SpeechModelDialog(),
  );
}

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog();

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  DownloadRequest? _request;
  String? _installed;
  PublishedUpdate? _update;
  File? _installer;
  String? _error;
  double? _progress;
  bool _checking = false;
  bool _opening = false;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final target = _updateTarget;
    if (target == null) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    final request = _request = DownloadRequest();
    try {
      final installed = await _updateChannel.invokeMethod<String>('version');
      if (installed == null) throw StateError('Missing installed version');
      if (!mounted) return;
      setState(() => _installed = installed);
      final update = await request.checkUpdate(installed, target);
      if (mounted) setState(() => _update = update);
    } on Object {
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)!.updateCheckFailed,
        );
      }
    } finally {
      request.close();
      _request = null;
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _download() async {
    final update = _update!;
    setState(() {
      _error = null;
      _progress = 0;
    });
    final request = _request = DownloadRequest();
    try {
      final cache = await getApplicationCacheDirectory();
      final file = await request.downloadUpdate(
        update,
        File(p.join(cache.path, 'markitdown-updates', update.fileName)),
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      if (mounted) setState(() => _installer = file);
    } on Object {
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)!.updateDownloadFailed,
        );
      }
    } finally {
      request.close();
      _request = null;
      if (mounted) setState(() => _progress = null);
    }
  }

  Future<void> _open() async {
    setState(() {
      _opening = true;
      _error = null;
    });
    try {
      if (Platform.isAndroid) {
        await _updateChannel.invokeMethod<void>(
          'openDownload',
          _update!.downloadUri.toString(),
        );
      } else if (Platform.isWindows) {
        await Process.start(
          _installer!.path,
          const [],
          mode: ProcessStartMode.detached,
        );
      } else {
        await _updateChannel.invokeMethod<void>(
          'openInstaller',
          _installer!.path,
        );
      }
      if (mounted) setState(() => _opened = true);
    } on Object {
      if (mounted) {
        setState(() {
          final l10n = AppLocalizations.of(context)!;
          if (!Platform.isAndroid) _installer = null;
          _error = Platform.isAndroid
              ? l10n.updateLinkFailed
              : l10n.updateOpenFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  void dispose() {
    _request?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final update = _update;
    final progress = _progress;
    final busy = _checking || progress != null || _opening;
    final (action, label) = switch ((update, _installer)) {
      (null, _) => (_check, l10n.updateCheckButton),
      _ when Platform.isAndroid => (_open, l10n.updateAndroidDownload),
      (_, null) => (_download, l10n.updateDownloadButton),
      _ when Platform.isMacOS => (_open, l10n.updateOpenDmg),
      _ => (_open, l10n.updateInstallButton),
    };
    final status = _status(l10n, update);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.updatesTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_installed case final installed?) ...[
            Text(
              l10n.updateInstalledVersion(installed),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
          ],
          Text(status),
          if (progress != null)
            _DownloadProgress(progress)
          else if (busy) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _opening ? null : () => Navigator.pop(context),
          child: Text(busy ? l10n.cancelButton : l10n.closeMaintenance),
        ),
        if (!busy && _updateTarget != null)
          FilledButton(onPressed: action, child: Text(label)),
      ],
    );
  }

  String _status(AppLocalizations l10n, PublishedUpdate? update) {
    if (_checking) return l10n.updateChecking;
    if (_error case final error?) return error;
    if (_updateTarget == null) return l10n.updateUnsupported;
    if (update == null) return l10n.updateCurrent;
    if (Platform.isAndroid && _opened) return l10n.updateAndroidInstructions;
    if (_installer == null) {
      return l10n.updateAvailable(update.version, _megabytes(update.size));
    }
    if (Platform.isMacOS) return l10n.updateMacInstructions;
    return _opened ? l10n.updateFollowInstaller : l10n.updateReady;
  }
}

class _SpeechModelDialog extends StatefulWidget {
  const _SpeechModelDialog();

  @override
  State<_SpeechModelDialog> createState() => _SpeechModelDialogState();
}

class _SpeechModelDialogState extends State<_SpeechModelDialog> {
  OptionalSpeechModel? _model;
  DownloadRequest? _request;
  bool _loading = true;
  bool _installed = false;
  bool _enabled = false;
  bool _changing = false;
  bool _failed = false;
  double? _progress;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final model = await optionalSpeechModel();
    try {
      final installed = await model?.isInstalled() ?? false;
      final enabled = installed && await model!.isEnabled();
      if (mounted) {
        setState(() {
          _model = model;
          _installed = installed;
          _enabled = enabled;
        });
      }
    } on FileSystemException {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _download() async {
    final model = _model!;
    setState(() {
      _progress = 0;
      _failed = false;
    });
    final request = _request = DownloadRequest();
    try {
      await request.downloadModel(
        model.download,
        model.file,
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      await model.setEnabled(true);
      if (mounted) {
        setState(() {
          _installed = true;
          _enabled = true;
        });
      }
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      request.close();
      _request = null;
      if (mounted) setState(() => _progress = null);
    }
  }

  Future<void> _setEnabled(bool enable) async {
    setState(() {
      _failed = false;
      _changing = true;
    });
    try {
      await _model!.setEnabled(enable);
      if (mounted) setState(() => _enabled = enable);
    } on FileSystemException {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _changing = false);
    }
  }

  @override
  void dispose() {
    _request?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final model = _model;
    final progress = _progress;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.speechModelsTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_loading)
            const LinearProgressIndicator()
          else if (model == null && !_failed)
            Text(l10n.speechModelUnavailable)
          else if (model != null) ...[
            if (_installed)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _enabled,
                onChanged: _changing ? null : _setEnabled,
                title: Text(l10n.speechModelUse),
                subtitle: Text(
                  _enabled ? l10n.speechModelNext : l10n.speechModelBundled,
                ),
              )
            else
              Text(l10n.speechModelWarning(_megabytes(model.download.size))),
            if (progress != null) _DownloadProgress(progress),
          ],
          if (_failed) Text(l10n.speechModelFailed),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _changing ? null : () => Navigator.pop(context),
          child: Text(
            progress != null ? l10n.cancelButton : l10n.closeMaintenance,
          ),
        ),
        if (model != null && !_installed && progress == null)
          FilledButton(
            onPressed: _download,
            child: Text(l10n.speechModelDownloadButton),
          ),
      ],
    );
  }
}

int _megabytes(int bytes) => (bytes / 1000000).round();

class _DownloadProgress extends StatelessWidget {
  final double value;

  const _DownloadProgress(this.value);

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).floor();
    final label = AppLocalizations.of(context)!.maintenanceProgress(percent);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(value: value, semanticsLabel: label),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }
}
