import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/album_detail_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../widgets/add_slide_bottom_sheet.dart';
import '../widgets/comment_slide_view.dart';
import '../widgets/goto_slide_bottom_sheet.dart';
import '../widgets/photo_slide_view.dart';
import '../widgets/pin_toolbox.dart';
import 'reorder_slides_screen.dart';

/// A custom ScrollPhysics that queries a dynamic condition to allow or block scrolling
/// without requiring the PageView to rebuild (which would destroy active gestures).
class ZoomableScrollPhysics extends ScrollPhysics {
  const ZoomableScrollPhysics({required this.isZoomed, super.parent});

  final ValueGetter<bool> isZoomed;

  @override
  ZoomableScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return ZoomableScrollPhysics(
      isZoomed: isZoomed,
      parent: buildParent(ancestor),
    );
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) {
    if (isZoomed()) return false;
    return super.shouldAcceptUserOffset(position);
  }
}

/// The screen has two modes: view (browse, follow pin links, immersion) and
/// edit (place and edit pins, edit titles and comments, delete slides).
class AlbumDetailScreen extends StatefulWidget {
  const AlbumDetailScreen({
    super.key,
    required this.album,
    required this.settingsController,
    this.controller,
  });

  final Album album;
  final SettingsController settingsController;
  final AlbumDetailController? controller;

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

enum _UnsavedChoice { save, discard }

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  late final AlbumDetailController _controller;
  late PageController _pageController;

  bool _isImmersive = false;
  bool _isImageZoomed = false;
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        AlbumDetailController(
          initialAlbum: widget.album,
          settingsController: widget.settingsController,
        );

    final initialPage = _controller.hasSlides
        ? 1000 * _controller.slides.length + _controller.currentIndex
        : 0;
    _pageController = PageController(initialPage: initialPage);

    _controller.addListener(_onControllerStateChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.defaultSlideTitle = context.l10n.detailDefaultSlideTitle;
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerStateChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    _pageController.dispose();
    if (_isImmersive) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
    super.dispose();
  }

  void _onControllerStateChanged() {
    if (!mounted) return;
    final currentRealIndex = _pageController.hasClients
        ? _pageController.page?.round()
        : 0;
    if (currentRealIndex != null && _controller.hasSlides) {
      final normalizedIndex = currentRealIndex % _controller.slides.length;
      if (normalizedIndex != _controller.currentIndex) {
        final offset = _controller.currentIndex - normalizedIndex;
        _pageController.jumpToPage(currentRealIndex + offset);
      }
    }
  }

  void _onPageChanged(int index) {
    if (!_controller.hasSlides) return;
    final normalizedIndex = index % _controller.slides.length;
    if (_controller.currentIndex != normalizedIndex) {
      _controller.goToSlide(normalizedIndex);
    }
  }

  void _toggleImmersiveMode() {
    setState(() {
      _isImmersive = !_isImmersive;
      if (_isImmersive) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: SystemUiOverlay.values,
        );
      }
    });
  }

  /// Tap on the slide background: toggles immersion in view mode, and only
  /// leaves immersion in edit mode (taps there are for placing pins).
  void _handleBackgroundTap() {
    if (_controller.isEditMode && !_isImmersive) return;
    _toggleImmersiveMode();
  }

  Future<void> _handleSave() async {
    await _controller.forceSaveAlbum();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.detailSaved),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleLeave() async {
    if (_isLeaving) return;
    _isLeaving = true;
    try {
      if (_controller.needsManualSave) {
        final l10n = context.l10n;
        final choice = await showDialog<_UnsavedChoice>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.detailUnsavedTitle),
            content: Text(l10n.detailUnsavedBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.commonCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(_UnsavedChoice.discard),
                child: Text(l10n.commonDiscard),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(_UnsavedChoice.save),
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        );
        if (choice == null || !mounted) return;
        if (choice == _UnsavedChoice.save) {
          await _controller.forceSaveAlbum();
        }
      } else {
        await _controller.flushPendingSave();
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      _isLeaving = false;
    }
  }

  Future<void> _handleAddSlide() async {
    final result = await showModalBottomSheet<AddSlideResult>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AddSlideBottomSheet(
        defaultStoreInApp:
            _controller.effectiveImageStorage == ImageStorageType.internal,
      ),
    );

    if (result == null || !mounted) return;

    switch (result.action) {
      case AddSlideAction.camera:
        await _controller.addPhotoSlideFromPicker(
          fromCamera: true,
          storeInApp: result.storeInApp,
        );
        break;
      case AddSlideAction.gallery:
        await _controller.addPhotoSlideFromPicker(
          fromCamera: false,
          storeInApp: result.storeInApp,
        );
        break;
      case AddSlideAction.comment:
        await _promptAddCommentSlide();
        break;
    }
  }

  Future<void> _promptAddCommentSlide() async {
    final textController = TextEditingController();
    final titleController = TextEditingController();
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.newCommentSlideTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: l10n.slideTitleOptional,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.commentFieldLabel,
                  hintText: l10n.commentFieldHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.detailAdd),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _controller.addCommentSlide(
        commentText: textController.text,
        customTitle: titleController.text.trim().isNotEmpty
            ? titleController.text.trim()
            : null,
      );
    }
  }

  Future<void> _handleEditTitle() async {
    final current = _controller.currentSlide;
    if (current == null) return;

    final controller = TextEditingController(text: current.title);
    final l10n = context.l10n;

    final String? newTitle = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editTitleTitle),
        content: TextField(
          controller: controller,
          maxLength: 40,
          decoration: InputDecoration(
            labelText: l10n.editTitleLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );

    if (newTitle != null && mounted) {
      await _controller.updateCurrentSlideTitle(newTitle);
    }
  }

  Future<void> _handleEditComment() async {
    final current = _controller.currentSlide;
    if (current == null) return;

    final controller = TextEditingController(text: current.comment ?? '');
    final l10n = context.l10n;

    final String? newComment = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editCommentTitle),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: l10n.editCommentLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );

    if (newComment != null && mounted) {
      await _controller.updateCurrentSlideComment(newComment);
    }
  }

  Future<void> _handleDeleteSlide() async {
    final currentId = _controller.currentSlide?.id;
    int orphanCount = 0;
    if (currentId != null) {
      for (final slide in _controller.slides) {
        if (slide.id == currentId) continue;
        for (final pin in slide.pins) {
          if (pin.hasLink && pin.targetSlideId == currentId) {
            orphanCount++;
          }
        }
      }
    }

    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteSlideTitle),
        content: Text(
          orphanCount > 0
              ? l10n.deleteSlideBodyWithLinks(orphanCount)
              : l10n.deleteSlideBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _controller.deleteCurrentSlide();
    }
  }

  Future<void> _handleGoTo() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => GoToSlideBottomSheet(controller: _controller),
    );
  }

  Future<void> _handleReorder() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => ReorderSlidesScreen(controller: _controller),
      ),
    );
  }

  Future<void> _handleAlbumSettings() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _AlbumSettingsDialog(controller: _controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final hasSlides = _controller.hasSlides;

        return PopScope(
          canPop: !_controller.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _handleLeave();
          },
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: _isImmersive ? null : _buildAppBar(),
            body: hasSlides ? _buildSlides() : _buildEmptyAlbumBody(),
            bottomNavigationBar: (hasSlides && !_isImmersive)
                ? _buildBottomBar()
                : null,
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final slide = _controller.currentSlide;
    final hasSlides = _controller.hasSlides;
    final isEditMode = _controller.isEditMode;

    return AppBar(
      backgroundColor: isEditMode ? colorScheme.secondaryContainer : null,
      title: InkWell(
        onTap: hasSlides && isEditMode ? _handleEditTitle : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      slide != null ? slide.title : _controller.album.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasSlides && isEditMode) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.edit_outlined, size: 16),
                  ],
                ],
              ),
              if (hasSlides)
                Text(
                  l10n.detailSlideCounter(
                    _controller.currentIndex + 1,
                    _controller.slides.length,
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (_controller.needsManualSave)
          IconButton(
            icon: Badge(
              isLabelVisible: _controller.hasUnsavedChanges,
              smallSize: 8,
              child: const Icon(Icons.save_outlined),
            ),
            tooltip: l10n.detailSave,
            onPressed: _controller.hasUnsavedChanges && !_controller.isSaving
                ? _handleSave
                : null,
          ),
        if (hasSlides)
          IconButton(
            icon: Icon(isEditMode ? Icons.check : Icons.edit_outlined),
            tooltip: isEditMode
                ? l10n.detailExitEditMode
                : l10n.detailEnterEditMode,
            onPressed: () => _controller.setEditMode(!isEditMode),
          ),
        if (hasSlides && !isEditMode)
          IconButton(
            icon: const Icon(Icons.fullscreen),
            tooltip: l10n.detailFullscreen,
            onPressed: _toggleImmersiveMode,
          ),
        if (slide != null && slide.isPhoto && slide.hasComment)
          IconButton(
            icon: Icon(
              _controller.showCommentView
                  ? Icons.photo_outlined
                  : Icons.notes_outlined,
            ),
            tooltip: _controller.showCommentView
                ? l10n.detailShowPhoto
                : l10n.detailShowComment,
            onPressed: _controller.toggleCommentView,
          ),
        PopupMenuButton<String>(
          tooltip: l10n.detailSlideOptions,
          onSelected: (val) {
            switch (val) {
              case 'goto':
                _handleGoTo();
                break;
              case 'reorder':
                _handleReorder();
                break;
              case 'album':
                _handleAlbumSettings();
                break;
              case 'delete':
                _handleDeleteSlide();
                break;
            }
          },
          itemBuilder: (ctx) => [
            if (hasSlides)
              _menuItem('goto', Icons.shortcut_rounded, l10n.detailGoTo),
            if (hasSlides && isEditMode)
              _menuItem('reorder', Icons.grid_view_rounded, l10n.detailReorder),
            _menuItem('album', Icons.tune_rounded, l10n.detailAlbumSettings),
            if (hasSlides && isEditMode) ...[
              const PopupMenuDivider(),
              _menuItem(
                'delete',
                Icons.delete_outline,
                l10n.commonDelete,
                color: colorScheme.error,
              ),
            ],
          ],
        ),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label, {
    Color? color,
  }) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Text(label, style: color != null ? TextStyle(color: color) : null),
        ],
      ),
    );
  }

  Widget _buildSlides() {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Stack(
      children: [
        PageView.builder(
          physics: ZoomableScrollPhysics(isZoomed: () => _isImageZoomed),
          controller: _pageController,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            final normalizedIndex = index % _controller.slides.length;
            final currentSlide = _controller.slides[normalizedIndex];
            return _buildSlideBody(currentSlide);
          },
        ),

        if (_controller.isEditMode && !_isImmersive)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              color: colorScheme.secondaryContainer.withValues(alpha: 0.9),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  l10n.detailEditModeBanner,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSecondaryContainer,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),

        if (_controller.canGoBack && !_isImmersive)
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton.small(
              heroTag: 'history_back',
              backgroundColor: colorScheme.primaryContainer,
              onPressed: _controller.goBackInHistory,
              tooltip: l10n.detailBack,
              child: Icon(
                Icons.keyboard_return_rounded,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyAlbumBody() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.collections_outlined,
              size: 80,
              color: colorScheme.primary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.detailEmptyTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.detailEmptyBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _handleAddSlide,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(l10n.detailAddSlide),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideBody(Slide slide) {
    if (slide.isComment || _controller.showCommentView) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleBackgroundTap,
        child: CommentSlideView(
          slide: slide,
          onEditComment: _controller.isEditMode ? _handleEditComment : null,
        ),
      );
    }

    return PhotoSlideView(
      slide: slide,
      controller: _controller,
      isImmersive: _isImmersive,
      onToggleComment: _controller.toggleCommentView,
      onTapBackground: _handleBackgroundTap,
      onZoomChanged: (isZoomed) {
        _isImageZoomed = isZoomed;
      },
    );
  }

  Widget _buildBottomBar() {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final slide = _controller.currentSlide;
    final showToolbox =
        _controller.isEditMode &&
        slide != null &&
        slide.isPhoto &&
        !_controller.showCommentView;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showToolbox) ...[
              PinToolbox(controller: _controller),
              const SizedBox(height: 4),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  tooltip: l10n.detailPrevious,
                  onPressed: _controller.slides.length > 1
                      ? () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                ),
                FilledButton.tonalIcon(
                  onPressed: _handleAddSlide,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.detailAdd),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios_rounded),
                  tooltip: l10n.detailNext,
                  onPressed: _controller.slides.length > 1
                      ? () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumSettingsDialog extends StatelessWidget {
  const _AlbumSettingsDialog({required this.controller});

  final AlbumDetailController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final current = controller.album.imageStorage;
        return AlertDialog(
          title: Text(l10n.albumSettingsTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.albumSettingsStorage,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.albumSettingsStorageHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              RadioGroup<ImageStorageType?>(
                groupValue: current,
                onChanged: controller.setAlbumImageStorage,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<ImageStorageType?>(
                      contentPadding: EdgeInsets.zero,
                      value: null,
                      title: Text(l10n.storageUseAppDefault),
                    ),
                    RadioListTile<ImageStorageType?>(
                      contentPadding: EdgeInsets.zero,
                      value: ImageStorageType.internal,
                      title: Text(l10n.storageCopy),
                    ),
                    RadioListTile<ImageStorageType?>(
                      contentPadding: EdgeInsets.zero,
                      value: ImageStorageType.gallery,
                      title: Text(l10n.storageGalleryLink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        );
      },
    );
  }
}
