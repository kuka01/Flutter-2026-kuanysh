import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

/// Developer-only: lets a tester point a DEBUG build at another host
/// without rebuilding. Shown only behind `if (kDebugMode)` in Settings.
class DevHostTile extends StatelessWidget {
  const DevHostTile({super.key});

  @override
  Widget build(BuildContext context) {
    final host = context.watch<SettingsModel>().devHost;
    return ListTile(
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(host ?? 'default (Env.host) · restart to apply'),
      onTap: () async {
        final settings = context.read<SettingsModel>();
        final picked = await showDialog<String>(
          context: context,
          builder: (_) => _HostDialog(initial: host ?? ''),
        );
        if (picked == null) return; // cancelled
        await settings.setDevHost(picked); // '' → back to default
      },
    );
  }
}

class _HostDialog extends StatefulWidget {
  const _HostDialog({required this.initial});

  final String initial;

  @override
  State<_HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<_HostDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API host'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'jsonplaceholder.typicode.com',
          helperText: 'Empty = default. Applies after a restart.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: const Text('Reset'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
