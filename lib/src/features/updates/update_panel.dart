import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'release_update_service.dart';

class UpdatePanel extends StatefulWidget {
  const UpdatePanel({super.key, this.createClient});
  final http.Client Function()? createClient;

  @override
  State<UpdatePanel> createState() => _UpdatePanelState();
}

class _UpdatePanelState extends State<UpdatePanel> {
  static const _android = MethodChannel('upi_lab/updates');
  http.Client? _client;
  Release? _release;
  String _message = '';
  double? _progress;
  bool _ready = false;
  bool _permission = false;

  @override
  void dispose() {
    _client?.close();
    super.dispose();
  }

  Future<void> _run(
      String label, Future<void> Function(ReleaseUpdateService) work) async {
    if (_client != null) return;
    final client = widget.createClient?.call() ?? http.Client();
    setState(() {
      _client = client;
      _message = label;
      _progress = null;
    });
    try {
      await work(ReleaseUpdateService(client));
    } on UpdateFailure catch (e) {
      _message = e.message;
      _ready = false;
      _permission = false;
    } on PlatformException catch (e) {
      _message = switch (e.code) {
        'settings' =>
          'Open Android Settings and allow installs from UPI Payment Lab, then return and tap Install.',
        'invalid' =>
          'This APK is incompatible or signed by a different key. Installation blocked.',
        _ =>
          'Android could not open the installer. Check device restrictions and retry.',
      };
      if (e.code == 'invalid') {
        _ready = false;
        _permission = false;
      }
    } on FileSystemException {
      _message = 'Could not save the APK. Check free space and retry.';
      _ready = false;
    } catch (_) {
      _message = 'Update failed. Check your internet connection and try again.';
    } finally {
      client.close();
      if (mounted) {
        setState(() {
          _client = null;
          _progress = null;
        });
      }
    }
  }

  void _check() {
    _ready = false;
    _permission = false;
    _release = null;
    _run('Checking GitHub Releases…', (service) async {
      final current = await PackageInfo.fromPlatform();
      _release = await service.check(int.parse(current.buildNumber));
      _message = _release == null
          ? 'No newer published build is available.'
          : 'Update available';
    });
  }

  Future<File> _apk() async =>
      File((await _android.invokeMethod<String>('path'))!);

  void _download(Release release) {
    _run('Downloading update…', (service) async {
      await service.download(release.apk, await _apk(), (value) {
        if (mounted &&
            (_progress == null || value == 1 || value - _progress! >= 0.01)) {
          setState(() {
            _progress = value;
            _message = value == 1
                ? 'Verifying download…'
                : 'Downloading ${(value * 100).floor()}%';
          });
        }
      });
      _ready = true;
      _message =
          'Checksum verified. Tap Install to check the signer and open Android’s installer.';
    });
  }

  void _install(Release release) {
    _run('Verifying APK…', (service) async {
      await service.verify(release.apk, await _apk());
      if (!mounted) return;
      final result = await _android.invokeMethod<String>(
          'install', {'code': release.code, 'version': release.version});
      _permission = result == 'permission';
      _message = _permission
          ? 'Android requires permission to install from this app. Open settings, allow this source, then return and tap Install.'
          : 'Approve Update in Android. If you canceled, tap Install to retry.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = _client != null;
    final release = _release;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text(
          'Updates come from GitHub Releases. Android will ask you to confirm installation.'),
      const SizedBox(height: 16),
      FilledButton.icon(
          onPressed: busy ? null : _check,
          icon: const Icon(Icons.system_update_outlined),
          label: const Text('Check for updates')),
      if (busy) LinearProgressIndicator(value: _progress),
      const SizedBox(height: 12),
      Semantics(liveRegion: true, child: Text(_message)),
      if (release != null) ...[
        const SizedBox(height: 12),
        Text('Version ${release.version} (build ${release.code})',
            style: Theme.of(context).textTheme.titleMedium),
        if (release.notes.isNotEmpty)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(release.notes)),
        if (_permission)
          OutlinedButton(
              onPressed: busy
                  ? null
                  : () => _run('Opening settings…', (_) async {
                        await _android.invokeMethod<void>('settings');
                        _message =
                            'Return here after granting permission and tap Install.';
                      }),
              child: const Text('Open settings')),
        FilledButton(
            onPressed: busy
                ? null
                : () => _ready ? _install(release) : _download(release),
            child: Text(_ready
                ? 'Install'
                : 'Download APK · ${(release.apk.size / 1000000).toStringAsFixed(1)} MB')),
      ],
    ]);
  }
}
