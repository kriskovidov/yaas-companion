import 'package:flutter/material.dart';

class DownloaderSetupDialog extends StatelessWidget {
  const DownloaderSetupDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Downloader'),
      content: const Text('Configure downloader sources on the host device.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
