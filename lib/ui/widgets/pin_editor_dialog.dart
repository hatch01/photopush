import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../l10n/l10n.dart';

class PinEditorDialog extends StatefulWidget {
  const PinEditorDialog({
    super.key,
    required this.pin,
    required this.availableSlides,
    this.isNew = false,
  });

  final Pin pin;
  final List<Slide> availableSlides;
  final bool isNew;

  @override
  State<PinEditorDialog> createState() => _PinEditorDialogState();
}

class _PinEditorDialogState extends State<PinEditorDialog> {
  late final TextEditingController _textController;
  late PinColor _selectedColor;
  late double _selectedSize;
  bool _hasLink = false;
  String? _selectedSlideId;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.pin.text ?? '');
    _selectedColor = widget.pin.color;
    _selectedSize = widget.pin.size;

    _hasLink =
        widget.pin.targetSlideId != null &&
        widget.pin.targetSlideId!.isNotEmpty;
    _selectedSlideId = _hasLink ? widget.pin.targetSlideId : null;

    // Ensure the selected target slide still exists in the available slides list
    if (_hasLink && _selectedSlideId != null) {
      final targetExists = widget.availableSlides.any(
        (s) => s.id == _selectedSlideId,
      );
      if (!targetExists) {
        _hasLink = false;
        _selectedSlideId = null;
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _textController.text.trim();

    final updatedPin = widget.pin.copyWith(
      color: _selectedColor,
      size: _selectedSize,
      text: text.isEmpty ? null : text,
      targetSlideId: _hasLink ? _selectedSlideId : null,
    );

    // copyWith keeps the previous type, so recompute it from text and link.
    final hasText = text.isNotEmpty;
    final hasLink = _hasLink && _selectedSlideId != null;

    PinType newType = PinType.info;
    if (hasText && hasLink) {
      newType = PinType.both;
    } else if (hasLink) {
      newType = PinType.link;
    }

    final finalPin = updatedPin.copyWith(type: newType);
    Navigator.of(context).pop(finalPin);
  }

  void _delete() {
    Navigator.of(context).pop('delete');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.pinEditorTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.pinEditorColor,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PinColor.values.map((c) {
                final isSelected = c == _selectedColor;
                return Tooltip(
                  message: c.label(l10n),
                  child: InkWell(
                    onTap: () => setState(() => _selectedColor = c),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(c.colorValue),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : Colors.grey.withValues(alpha: 0.5),
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            Text(
              l10n.pinEditorSize,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                const Text('x1.0'),
                Expanded(
                  child: Slider(
                    value: _selectedSize,
                    min: 1.0,
                    max: 3.0,
                    divisions: 4, // 1.0, 1.5, 2.0, 2.5, 3.0
                    label: 'x${_selectedSize.toStringAsFixed(1)}',
                    onChanged: (val) => setState(() => _selectedSize = val),
                  ),
                ),
                const Text('x3.0'),
              ],
            ),
            const SizedBox(height: 8),

            TextField(
              controller: _textController,
              maxLines: 4,
              maxLength: 400,
              decoration: InputDecoration(
                labelText: l10n.pinEditorText,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.pinEditorLink,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              value: _hasLink,
              onChanged: widget.availableSlides.isEmpty
                  ? null
                  : (val) {
                      setState(() {
                        _hasLink = val;
                        if (_hasLink &&
                            _selectedSlideId == null &&
                            widget.availableSlides.isNotEmpty) {
                          _selectedSlideId = widget.availableSlides.first.id;
                        }
                      });
                    },
            ),
            if (_hasLink && widget.availableSlides.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _selectedSlideId,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: widget.availableSlides.map((s) {
                  return DropdownMenuItem(value: s.id, child: Text(s.title));
                }).toList(),
                onChanged: (val) => setState(() => _selectedSlideId = val),
              ),
          ],
        ),
      ),
      actions: [
        if (!widget.isNew)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: Text(l10n.commonDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
      ],
    );
  }
}
