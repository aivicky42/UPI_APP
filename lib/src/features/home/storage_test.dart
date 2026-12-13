import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageTest extends StatefulWidget {
  const StorageTest({super.key});

  @override
  State<StorageTest> createState() => _StorageTestState();
}

class _StorageTestState extends State<StorageTest> {
  static const _key = 'phase0.storage_test';
  final _text = TextEditingController();
  final _store = SharedPreferencesAsync();
  bool _busy = false;
  String _status = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _access({required bool save}) async {
    if (save && _text.text.trim().isEmpty) {
      setState(() => _status = 'Enter a test value first.');
      return;
    }
    setState(() => _busy = true);
    try {
      if (save) {
        await _store.setString(_key, _text.text);
        _status = 'Saved on this device.';
      } else {
        final value = await _store.getString(_key);
        if (!mounted) return;
        if (value != null) _text.text = value;
        _status =
            value == null ? 'No saved value yet.' : 'Loaded from storage.';
      }
    } on Exception {
      _status = 'Storage unavailable. Try again.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: const Text('Local storage test'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Use sample text only. Never enter PINs, passwords or payment details.'),
            const SizedBox(height: 16),
            TextField(
              controller: _text,
              enabled: !_busy,
              maxLength: 100,
              onChanged: (_) => setState(() => _status = ''),
              decoration: const InputDecoration(
                labelText: 'Test value',
                border: OutlineInputBorder(),
              ),
            ),
            Semantics(liveRegion: true, child: Text(_status)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
          OutlinedButton(
              onPressed: _busy ? null : () => _access(save: false),
              child: const Text('Load')),
          FilledButton(
              onPressed: _busy ? null : () => _access(save: true),
              child: const Text('Save')),
        ],
      );
}
