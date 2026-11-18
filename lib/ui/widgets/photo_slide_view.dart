import 'dart:io';

import 'package:flutter/material.dart';

import '../../controllers/album_detail_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import 'pin_editor_dialog.dart';
import 'pin_view.dart';

/// View displaying a photo slide with fallback handling for missing images
/// and interactive pins overlay.
///
/// Behaviour depends on [AlbumDetailController.isEditMode]:
/// - view mode: tapping the photo calls [onTapBackground] (immersion),
///   tapping a pin shows its bubble and follows its link;
/// - edit mode: tapping the photo places a pin, tapping a pin edits it.
class PhotoSlideView extends StatefulWidget {
  const PhotoSlideView({
    super.key,
    required this.slide,
    required this.controller,
    required this.onToggleComment,
    this.isImmersive = false,
    this.onTapBackground,
    this.onZoomChanged,
  });

  final Slide slide;
  final AlbumDetailController controller;
  final VoidCallback onToggleComment;
  final bool isImmersive;
  final VoidCallback? onTapBackground;
  final ValueChanged<bool>? onZoomChanged;

  @override
  State<PhotoSlideView> createState() => _PhotoSlideViewState();
}

class _PhotoSlideViewState extends State<PhotoSlideView> {
  bool _pinsVisible = true;
  bool _isZoomed = false;
  final TransformationController _transformationController =
      TransformationController();
  TapDownDetails? _doubleTapDetails;
  late Future<File?> _imageFuture;

  bool get _isEditMode => widget.controller.isEditMode;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformationChanged);
    _imageFuture = widget.controller.resolveImageFile(widget.slide.image);
  }

  @override
  void didUpdateWidget(covariant PhotoSlideView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slide.image != widget.slide.image) {
      _imageFuture = widget.controller.resolveImageFile(widget.slide.image);
    }
  }

  void _onTransformationChanged() {
    final isZoomed = _transformationController.value.getMaxScaleOnAxis() > 1.01;
    if (isZoomed != _isZoomed) {
      _isZoomed = isZoomed;
      widget.onZoomChanged?.call(_isZoomed);
    }
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTapDown(TapDownDetails details) {
    _doubleTapDetails = details;
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      final position = _doubleTapDetails?.localPosition ?? Offset.zero;
      _transformationController.value = Matrix4.identity()
        // ignore: deprecated_member_use
        ..translate(-position.dx * 1.5, -position.dy * 1.5)
        // ignore: deprecated_member_use
        ..scale(2.5);
    }
  }

  /// Handles a tap on the painted image. [imageSize] is the size of the
  /// image as laid out, so the normalized coordinates are image-relative.
  Future<void> _handleImageTap(TapUpDetails details, Size imageSize) async {
    if (!_isEditMode || widget.isImmersive) {
      widget.onTapBackground?.call();
      return;
    }
    if (imageSize.isEmpty) return;

    final normalizedX = (details.localPosition.dx / imageSize.width).clamp(
      0.0,
      1.0,
    );
    final normalizedY = (details.localPosition.dy / imageSize.height).clamp(
      0.0,
      1.0,
    );

    final newPin = Pin(
      x: normalizedX,
      y: normalizedY,
      color:
          widget.controller.settingsController?.defaultPinColor ??
          PinColor.yellow,
      size: widget.controller.settingsController?.defaultPinSize ?? 1.5,
    );

    await _openPinEditor(newPin, isNew: true);
  }

  Future<void> _openPinEditor(Pin pin, {bool isNew = false}) async {
    final availableTargets = widget.controller.slides
        .where((s) => s.id != widget.slide.id)
        .toList();

    final dynamic result = await showDialog(
      context: context,
      builder: (ctx) => PinEditorDialog(
        pin: pin,
        availableSlides: availableTargets,
        isNew: isNew,
      ),
    );

    if (result == null) return;

    if (result == 'delete') {
      if (!isNew) {
        await widget.controller.deletePin(pin.id);
      }
    } else if (result is Pin) {
      if (isNew) {
        await widget.controller.addPin(result);
      } else {
        await widget.controller.updatePin(result);
      }
    }
  }

  void _handlePinTap(Pin pin) {
    if (_isEditMode) {
      _openPinEditor(pin);
      return;
    }
    if (pin.hasLink && pin.targetSlideId != null) {
      final targetIndex = widget.controller.slides.indexWhere(
        (s) => s.id == pin.targetSlideId,
      );
      if (targetIndex != -1) {
        // Pushes the current slide on the link history so ↩ can return.
        widget.controller.navigateToSlideViaLink(targetIndex);
      }
    }
  }

  Widget _buildPinsLayer(BoxConstraints box) {
    final imageSize = Size(box.maxWidth, box.maxHeight);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => _handleImageTap(details, imageSize),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_pinsVisible || _isEditMode)
            ...widget.slide.pins.map((pin) {
              final hitSize = PinView.hitSizeFor(pin);
              return Positioned(
                key: ValueKey(pin.id),
                left: pin.x * imageSize.width - hitSize / 2,
                top: pin.y * imageSize.height - hitSize / 2,
                child: PinView(
                  pin: pin,
                  showBubbleOnTap: !_isEditMode,
                  onTap: () => _handlePinTap(pin),
                  onLongPress: () => _openPinEditor(pin),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final showOverlays = !widget.isImmersive;

    return Stack(
      children: [
        Positioned.fill(
          child: FutureBuilder<File?>(
            future: _imageFuture,
            builder: (context, snapshot) {
              final file = snapshot.data;

              if (file != null) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onTapBackground,
                  onDoubleTapDown: _handleDoubleTapDown,
                  onDoubleTap: _handleDoubleTap,
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    minScale: 1.0,
                    maxScale: 6.0,
                    clipBehavior: Clip.none,
                    boundaryMargin: EdgeInsets.all(
                      MediaQuery.of(context).size.height,
                    ), // Allow panning outside the strict constraints
                    onInteractionEnd: (details) {
                      if (_transformationController.value.getMaxScaleOnAxis() <=
                          1.01) {
                        _transformationController.value = Matrix4.identity();
                      }
                    },
                    child: Center(
                      // The Stack shrink-wraps the painted image, so the
                      // pins layer gets exactly the image's size.
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Image.file(file, fit: BoxFit.contain),
                          Positioned.fill(
                            child: LayoutBuilder(
                              builder: (context, box) => _buildPinsLayer(box),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox.shrink();
              }

              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        size: 72,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.photoNotFound,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorScheme.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.slide.image?.isGallery == true
                            ? l10n.photoNotFoundGallery
                            : l10n.photoNotFoundInternal,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await widget.controller.reassociateImage(
                            widget.slide.id,
                            fromCamera: false,
                            storeInApp: widget.slide.image?.isInternal ?? true,
                          );
                        },
                        icon: const Icon(Icons.image_search_rounded),
                        label: Text(l10n.photoReassociate),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        if (showOverlays && widget.slide.image != null)
          Positioned(
            left: 16,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.slide.image!.isInternal
                        ? Icons.sd_storage
                        : Icons.photo_library,
                    size: 14,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.slide.image!.isInternal
                        ? l10n.photoStoredLocally
                        : l10n.photoGalleryLink,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),

        if (showOverlays && !_isEditMode && widget.slide.hasPins)
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton.small(
              heroTag: null,
              backgroundColor: colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.8,
              ),
              onPressed: () => setState(() => _pinsVisible = !_pinsVisible),
              tooltip: _pinsVisible ? l10n.photoHidePins : l10n.photoShowPins,
              child: Icon(
                _pinsVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),

        if (showOverlays && widget.slide.hasComment)
          Positioned(
            right: 16,
            bottom: 16,
            child: ActionChip(
              avatar: const Icon(Icons.notes, size: 18),
              label: Text(l10n.photoReadComment),
              onPressed: widget.onToggleComment,
            ),
          ),
      ],
    );
  }
}
