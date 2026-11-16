import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../l10n/l10n.dart';

class RenameAlbumDialog extends StatefulWidget {
  const RenameAlbumDialog({
    super.key,
    required this.currentName,
    required this.existingAlbumNames,
  });

  final String currentName;
  final Set<String> existingAlbumNames;

  @override
  State<RenameAlbumDialog> createState() => _RenameAlbumDialogState();
}

class _RenameAlbumDialogState extends State<RenameAlbumDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorMessage = context.l10n.albumNameEmpty);
      return;
    }

    if (trimmed.length > 80) {
      setState(() => _errorMessage = context.l10n.albumNameTooLong);
      return;
    }

    if (Album.forbiddenCharactersRegex.hasMatch(trimmed)) {
      setState(() => _errorMessage = context.l10n.albumNameForbiddenChars);
      return;
    }

    final lower = trimmed.toLowerCase();
    final currentLower = widget.currentName.toLowerCase();
    if (lower != currentLower) {
      final alreadyExists = widget.existingAlbumNames.any(
        (name) => name.toLowerCase() == lower,
      );
      if (alreadyExists) {
        setState(() => _errorMessage = context.l10n.albumNameTaken);
        return;
      }
    }

    setState(() => _errorMessage = null);
  }

  void _submit() {
    final name = _controller.text.trim();
    _validate(name);

    if (_errorMessage != null) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final hasChanges =
        _controller.text.trim() != widget.currentName &&
        _controller.text.trim().isNotEmpty &&
        _errorMessage == null;

    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.renameAlbumTitle),
      content: TextField(
        controller: _controller,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.renameAlbumLabel,
          errorText: _errorMessage,
          border: const OutlineInputBorder(),
        ),
        onChanged: _validate,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: hasChanges ? _submit : null,
          child: Text(l10n.renameAlbumSubmit),
        ),
      ],
    );
  }
}
