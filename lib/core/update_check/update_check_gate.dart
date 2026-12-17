import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_update_service.dart';

/// Runs a single update check after the first frame and prompts the user when
/// a newer version is available.
class UpdateCheckGate extends StatefulWidget {
  const UpdateCheckGate({super.key, required this.child, this.service});

  final Widget child;
  final UpdateCheckService? service;

  @override
  State<UpdateCheckGate> createState() => _UpdateCheckGateState();
}

class _UpdateCheckGateState extends State<UpdateCheckGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runCheck());
  }

  Future<void> _runCheck() async {
    if (_checked) return;
    _checked = true;
    final service = widget.service ?? UpdateCheckService();
    final update = await service.checkForUpdate();
    if (!mounted || update == null) return;
    await _showPrompt(update);
  }

  Future<void> _showPrompt(AppUpdateInfo update) async {
    final download = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Update available'),
        content: Text(
          [
            'A new version of Khata (${update.displayVersion}) is available.',
            if (update.releaseNotes?.isNotEmpty ?? false) update.releaseNotes!,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Later'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (download != true) return;
    if (!mounted) return;

    final ok = await launchUrl(
      Uri.parse(update.downloadUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the download link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
