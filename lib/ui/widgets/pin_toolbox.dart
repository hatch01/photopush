import 'package:flutter/material.dart';

import '../../controllers/album_detail_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';

/// Edit-mode toolbox: color and size applied to the next pins placed.
class PinToolbox extends StatelessWidget {
  const PinToolbox({super.key, required this.controller});

  final AlbumDetailController controller;

  static const List<double> sizes = [1.0, 1.5, 2.0, 2.5, 3.0];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...PinColor.values.map((color) {
            final selected = color == controller.pinToolColor;
            return Tooltip(
              message: '${l10n.pinToolboxColor}: ${color.label(l10n)}',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => controller.setPinToolColor(color),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(color.colorValue).withValues(alpha: 0.75),
                        border: Border.all(
                          color: selected
                              ? colorScheme.primary
                              : colorScheme.outline,
                          width: selected ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(width: 8),
          Tooltip(
            message: l10n.pinToolboxSize,
            child: DropdownButton<double>(
              value: controller.pinToolSize,
              underline: const SizedBox.shrink(),
              items: sizes
                  .map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text('x${s.toStringAsFixed(1)}'),
                    ),
                  )
                  .toList(),
              onChanged: (s) {
                if (s != null) controller.setPinToolSize(s);
              },
            ),
          ),
        ],
      ),
    );
  }
}
