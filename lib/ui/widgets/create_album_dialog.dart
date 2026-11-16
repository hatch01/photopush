import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../l10n/l10n.dart';

class CreateAlbumDialog extends StatefulWidget {
  const CreateAlbumDialog({super.key, required this.existingAlbumNames});

  final Set<String> existingAlbumNames;

  @override
  State<CreateAlbumDialog> createState() => _CreateAlbumDialogState();
}

class _CreateAlbumDialogState extends State<CreateAlbumDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorMessage = null);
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
    final alreadyExists = widget.existingAlbumNames.any(
      (name) => name.toLowerCase() == lower,
    );

    if (alreadyExists) {
      setState(() => _errorMessage = context.l10n.albumNameTaken);
      return;
    }

    setState(() => _errorMessage = null);
  }

  void _submit() {
    final name = _controller.text.trim();
    _validate(name);

    if (name.isEmpty) {
      setState(() => _errorMessage = context.l10n.albumNameEmpty);
      return;
    }

    if (_errorMessage != null) return;

    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.createAlbumTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.createAlbumLabel,
              hintText: l10n.createAlbumHint,
              errorText: _errorMessage,
              border: const OutlineInputBorder(),
            ),
            onChanged: _validate,
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _controller.text.trim().isNotEmpty && _errorMessage == null
              ? _submit
              : null,
          child: Text(l10n.createAlbumSubmit),
        ),
      ],
    );
  }
}
