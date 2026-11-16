import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

class DeleteAlbumDialog extends StatelessWidget {
  const DeleteAlbumDialog({super.key, required this.albumName});

  final String albumName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: colorScheme.error),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.deleteAlbumTitle)),
        ],
      ),
      content: Text(l10n.deleteAlbumBody(albumName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.deleteAlbumConfirm),
        ),
      ],
    );
  }
}
