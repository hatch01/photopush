import 'package:flutter/material.dart';

import '../../models/models.dart';

/// Renders a single pin as a round, translucent marker centred on its point.
///
/// The widget's own box is the touch target ([hitSizeFor]), which is never
/// smaller than 48 dp; the visible disc is drawn in its centre.
class PinView extends StatefulWidget {
  const PinView({
    super.key,
    required this.pin,
    required this.onTap,
    this.onLongPress,
    this.showBubbleOnTap = true,
  });

  final Pin pin;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Whether tapping toggles the text bubble (view mode only).
  final bool showBubbleOnTap;

  static const double baseDiameter = 24.0;

  /// Minimum touch target, per accessibility guidelines.
  static const double minHitSize = 48.0;

  static double diameterFor(Pin pin) => baseDiameter * pin.size;

  static double hitSizeFor(Pin pin) {
    final diameter = diameterFor(pin);
    return diameter > minHitSize ? diameter : minHitSize;
  }

  @override
  State<PinView> createState() => _PinViewState();
}

class _PinViewState extends State<PinView> {
  bool _showBubble = false;

  void _handleTap() {
    if (widget.showBubbleOnTap && widget.pin.hasText) {
      setState(() => _showBubble = !_showBubble);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final pin = widget.pin;
    final color = Color(pin.color.colorValue);
    final diameter = PinView.diameterFor(pin);
    final hitSize = PinView.hitSizeFor(pin);
    final isLight = color.computeLuminance() > 0.5;
    final borderColor = isLight ? Colors.black87 : Colors.white;

    return SizedBox(
      width: hitSize,
      height: hitSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (_showBubble && widget.showBubbleOnTap && pin.hasText)
            Positioned(
              bottom: hitSize / 2 + diameter / 2 + 4,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                color: Colors.black87,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    pin.text!,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          Semantics(
            button: true,
            label: pin.text,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleTap,
              onLongPress: widget.onLongPress,
              child: SizedBox(
                width: hitSize,
                height: hitSize,
                child: Center(
                  child: Container(
                    width: diameter,
                    height: diameter,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.55),
                      border: Border.all(
                        color: borderColor.withValues(alpha: 0.9),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 4),
                      ],
                    ),
                    child: pin.hasLink
                        ? Icon(
                            Icons.link,
                            size: diameter * 0.55,
                            color: borderColor,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
