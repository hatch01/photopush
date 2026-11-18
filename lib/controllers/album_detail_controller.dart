import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../models/models.dart';
import '../services/services.dart';
import 'settings_controller.dart';

class AlbumDetailController extends ChangeNotifier {
  AlbumDetailController({
    required Album initialAlbum,
    AlbumStorageService? storageService,
    ImageProcessorService? imageProcessor,
    ImagePickerService? imagePicker,
    this.settingsController,
  }) : _album = initialAlbum,
       _storageService = storageService ?? AlbumStorageService(),
       _imageProcessor = imageProcessor ?? const ImageProcessorService(),
       _imagePicker = imagePicker ?? DefaultImagePickerService(),
       _currentIndex = initialAlbum.slides.isNotEmpty ? 0 : -1,
       _pinToolColor = settingsController?.defaultPinColor ?? PinColor.yellow,
       _pinToolSize = settingsController?.defaultPinSize ?? 1.5;

  final AlbumStorageService _storageService;
  final ImageProcessorService _imageProcessor;
  final ImagePickerService _imagePicker;
  final SettingsController? settingsController;

  Album _album;
  int _currentIndex;
  bool _isSaving = false;
  bool _showCommentView = false;
  bool _isEditMode = false;
  bool _hasUnsavedChanges = false;
  bool _isDisposed = false;
  PinColor _pinToolColor;
  double _pinToolSize;
  final List<int> _navigationHistory = [];

  /// Builds the default title of a new slide from its 1-based position.
  /// The UI replaces it with a translated version.
  String Function(int number) defaultSlideTitle = (n) => 'Slide $n';

  Timer? _autoSaveTimer;

  @override
  void dispose() {
    _isDisposed = true;
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  bool get _autoSaveEnabled => settingsController?.autoSaveEnabled ?? true;

  bool get hasUnsavedChanges => _hasUnsavedChanges;

  bool get needsManualSave => !_autoSaveEnabled;

  void _markDirty() {
    _hasUnsavedChanges = true;
    if (!_autoSaveEnabled) return;

    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(const Duration(milliseconds: 1500), () async {
      await forceSaveAlbum();
    });
  }

  Future<void> forceSaveAlbum() async {
    _autoSaveTimer?.cancel();
    _isSaving = true;
    notifyListeners();

    try {
      _album = _album.copyWith(updatedAt: DateTime.now().toUtc());
      await _storageService.saveAlbum(_album);
      _hasUnsavedChanges = false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Writes pending changes right away if auto-save is enabled.
  /// Used when leaving the screen or the edit mode.
  Future<void> flushPendingSave() async {
    if (_hasUnsavedChanges && _autoSaveEnabled) {
      await forceSaveAlbum();
    }
  }

  /// In edit mode, taps place and edit pins; in view mode they follow links.
  bool get isEditMode => _isEditMode;

  Future<void> setEditMode(bool enabled) async {
    if (enabled == _isEditMode) return;
    _isEditMode = enabled;
    notifyListeners();
    if (!enabled) await flushPendingSave();
  }

  PinColor get pinToolColor => _pinToolColor;

  double get pinToolSize => _pinToolSize;

  void setPinToolColor(PinColor color) {
    if (color == _pinToolColor) return;
    _pinToolColor = color;
    notifyListeners();
  }

  void setPinToolSize(double size) {
    final clamped = size.clamp(1.0, 3.0);
    if (clamped == _pinToolSize) return;
    _pinToolSize = clamped;
    notifyListeners();
  }

  /// Storage mode used for new photos: the album override, else the app default.
  ImageStorageType get effectiveImageStorage =>
      _album.imageStorage ??
      settingsController?.defaultImageStorage ??
      ImageStorageType.internal;

  /// Sets or clears (null) the album's own photo storage mode.
  Future<void> setAlbumImageStorage(ImageStorageType? storage) async {
    if (storage == _album.imageStorage) return;
    _album = _album.copyWith(imageStorage: storage);
    notifyListeners();
    _markDirty();
  }

  Album get album => _album;
  int get currentIndex => _currentIndex;
  bool get isSaving => _isSaving;
  bool get showCommentView => _showCommentView;
  bool get canGoBack => _navigationHistory.isNotEmpty;

  List<Slide> get slides => _album.slides;
  bool get isEmpty => slides.isEmpty;
  bool get hasSlides => slides.isNotEmpty;

  Slide? get currentSlide {
    if (_currentIndex >= 0 && _currentIndex < slides.length) {
      return slides[_currentIndex];
    }
    return null;
  }

  void toggleCommentView() {
    _showCommentView = !_showCommentView;
    notifyListeners();
  }

  void nextSlide() {
    if (slides.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % slides.length;
    _showCommentView = false;
    _navigationHistory.clear(); // Swipe resets history
    notifyListeners();
  }

  void previousSlide() {
    if (slides.isEmpty) return;
    _currentIndex = (_currentIndex - 1 + slides.length) % slides.length;
    _showCommentView = false;
    _navigationHistory.clear(); // Swipe resets history
    notifyListeners();
  }

  /// Jumps directly to a slide without pushing to history (e.g. from grid)
  void goToSlide(int index) {
    if (index >= 0 && index < slides.length && index != _currentIndex) {
      _currentIndex = index;
      _showCommentView = false;
      _navigationHistory.clear();
      notifyListeners();
    }
  }

  /// Navigates to a slide via a pin link, keeping track of history.
  void navigateToSlideViaLink(int index) {
    if (index >= 0 && index < slides.length && index != _currentIndex) {
      _navigationHistory.add(_currentIndex);
      _currentIndex = index;
      _showCommentView = false;
      notifyListeners();
    }
  }

  void goBackInHistory() {
    if (_navigationHistory.isNotEmpty) {
      final previous = _navigationHistory.removeLast();
      if (previous < 0 || previous >= slides.length) return;
      _currentIndex = previous;
      _showCommentView = false;
      notifyListeners();
    }
  }

  Future<void> reorderSlides(int oldIndex, int newIndex) async {
    if (oldIndex < 0 ||
        oldIndex >= slides.length ||
        newIndex < 0 ||
        newIndex >= slides.length) {
      return;
    }

    if (oldIndex == newIndex) return;

    final newSlides = List<Slide>.from(slides);
    final slide = newSlides.removeAt(oldIndex);
    newSlides.insert(newIndex, slide);

    // Update currentIndex to follow the slide we were currently looking at
    if (_currentIndex == oldIndex) {
      _currentIndex = newIndex;
    } else if (_currentIndex > oldIndex && _currentIndex <= newIndex) {
      _currentIndex--;
    } else if (_currentIndex < oldIndex && _currentIndex >= newIndex) {
      _currentIndex++;
    }

    _album = _album.copyWith(
      slides: newSlides,
      updatedAt: DateTime.now().toUtc(),
    );

    // History stores indices, which are meaningless after a reorder.
    _navigationHistory.clear();
    notifyListeners();
    _markDirty();
  }

  Future<void> reassociateImage(
    String slideId, {
    required bool fromCamera,
    bool storeInApp = true,
  }) async {
    final file = fromCamera
        ? await _imagePicker.pickFromCamera()
        : await _imagePicker.pickFromGallery();
    if (file == null) return;

    final slideIndex = slides.indexWhere((s) => s.id == slideId);
    if (slideIndex == -1) return;

    _isSaving = true;
    notifyListeners();

    try {
      final ImageSource imageSource;

      if (storeInApp) {
        final imagesDir = await _storageService.getImagesDirectory(_album.name);
        final processedFile = await _imageProcessor.processAndSaveImage(
          sourceFile: file,
          targetImagesDir: imagesDir,
        );

        imageSource = ImageSource(
          storageType: ImageStorageType.internal,
          path: p.join('images', p.basename(processedFile.path)),
          originalFileName: p.basename(file.path),
          fileSize: processedFile.lengthSync(),
        );
      } else {
        imageSource = ImageSource(
          storageType: ImageStorageType.gallery,
          path: file.path,
          originalFileName: p.basename(file.path),
          fileSize: file.lengthSync(),
        );
      }

      final updatedSlide = slides[slideIndex].copyWith(image: imageSource);
      final newSlides = List<Slide>.from(slides);
      newSlides[slideIndex] = updatedSlide;

      _album = _album.copyWith(
        slides: newSlides,
        updatedAt: DateTime.now().toUtc(),
      );

      await _storageService.saveAlbum(_album);
      _hasUnsavedChanges = false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<Slide?> addPhotoSlideFromPicker({
    required bool fromCamera,
    bool? storeInApp,
    String? customTitle,
    String? comment,
  }) async {
    final file = fromCamera
        ? await _imagePicker.pickFromCamera()
        : await _imagePicker.pickFromGallery();

    if (file == null) return null;

    return addPhotoSlide(
      sourceFile: file,
      storeInApp: storeInApp,
      customTitle: customTitle,
      comment: comment,
    );
  }

  Future<Slide> addPhotoSlide({
    required File sourceFile,
    bool? storeInApp,
    String? customTitle,
    String? comment,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final defaultTitle = customTitle?.trim().isNotEmpty == true
          ? customTitle!.trim()
          : defaultSlideTitle(slides.length + 1);

      final ImageSource imageSource;
      final shouldStoreInternal =
          storeInApp ?? (effectiveImageStorage == ImageStorageType.internal);

      if (shouldStoreInternal) {
        final imagesDir = await _storageService.getImagesDirectory(_album.name);
        final processedFile = await _imageProcessor.processAndSaveImage(
          sourceFile: sourceFile,
          targetImagesDir: imagesDir,
        );

        imageSource = ImageSource(
          storageType: ImageStorageType.internal,
          path: p.join('images', p.basename(processedFile.path)),
          originalFileName: p.basename(sourceFile.path),
          fileSize: processedFile.lengthSync(),
        );

        if (_album.coverPath == null || _album.slides.isEmpty) {
          final albumDir = await _storageService.getAlbumDirectory(_album.name);
          await _imageProcessor.generateCoverThumbnail(
            photoFile: processedFile,
            albumDir: albumDir,
          );
        }
      } else {
        imageSource = ImageSource(
          storageType: ImageStorageType.gallery,
          path: sourceFile.path,
          originalFileName: p.basename(sourceFile.path),
          fileSize: sourceFile.lengthSync(),
        );
      }

      final newSlide = Slide(
        type: SlideType.photo,
        title: defaultTitle,
        comment: comment,
        image: imageSource,
      );

      final newSlides = List<Slide>.from(slides);
      final insertIndex = _currentIndex >= 0 && _currentIndex < newSlides.length
          ? _currentIndex + 1
          : newSlides.length;

      newSlides.insert(insertIndex, newSlide);

      _album = _album.copyWith(
        slides: newSlides,
        coverPath: _album.coverPath ?? 'cover.jpg',
        updatedAt: DateTime.now().toUtc(),
      );

      await _storageService.saveAlbum(_album);
      _hasUnsavedChanges = false;
      _currentIndex = insertIndex;
      _showCommentView = false;
      return newSlide;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<Slide> addCommentSlide({
    required String commentText,
    String? customTitle,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final defaultTitle = customTitle?.trim().isNotEmpty == true
          ? customTitle!.trim()
          : defaultSlideTitle(slides.length + 1);

      final newSlide = Slide(
        type: SlideType.comment,
        title: defaultTitle,
        comment: commentText.trim(),
      );

      final newSlides = List<Slide>.from(slides);
      final insertIndex = _currentIndex >= 0 && _currentIndex < newSlides.length
          ? _currentIndex + 1
          : newSlides.length;

      newSlides.insert(insertIndex, newSlide);

      _album = _album.copyWith(
        slides: newSlides,
        updatedAt: DateTime.now().toUtc(),
      );

      await _storageService.saveAlbum(_album);
      _hasUnsavedChanges = false;
      _currentIndex = insertIndex;
      _showCommentView = true;
      return newSlide;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> updateCurrentSlideTitle(String newTitle) async {
    if (currentSlide == null) return;
    final updatedSlide = currentSlide!.copyWith(title: newTitle);
    await _replaceCurrentSlide(updatedSlide);
  }

  Future<void> updateCurrentSlideComment(String? newComment) async {
    if (currentSlide == null) return;
    final updatedSlide = currentSlide!.copyWith(comment: newComment?.trim());
    await _replaceCurrentSlide(updatedSlide);
  }

  Future<void> deleteCurrentSlide() async {
    if (currentSlide == null) return;

    final newSlides = List<Slide>.from(slides)..removeAt(_currentIndex);
    _album = _album.copyWith(
      slides: newSlides,
      updatedAt: DateTime.now().toUtc(),
    );

    await _storageService.saveAlbum(_album);
    _hasUnsavedChanges = false;

    if (_currentIndex >= newSlides.length) {
      _currentIndex = newSlides.length - 1;
    }
    _navigationHistory.clear();
    notifyListeners();
  }

  Future<void> addPin(Pin pin) async {
    if (currentSlide == null) return;
    final newPins = List<Pin>.from(currentSlide!.pins)..add(pin);
    final updatedSlide = currentSlide!.copyWith(pins: newPins);
    await _replaceCurrentSlide(updatedSlide);
  }

  Future<void> updatePin(Pin pin) async {
    if (currentSlide == null) return;
    final newPins = currentSlide!.pins
        .map((p) => p.id == pin.id ? pin : p)
        .toList();
    final updatedSlide = currentSlide!.copyWith(pins: newPins);
    await _replaceCurrentSlide(updatedSlide);
  }

  Future<void> deletePin(String pinId) async {
    if (currentSlide == null) return;
    final newPins = currentSlide!.pins.where((p) => p.id != pinId).toList();
    final updatedSlide = currentSlide!.copyWith(pins: newPins);
    await _replaceCurrentSlide(updatedSlide);
  }

  Future<void> _replaceCurrentSlide(Slide updatedSlide) async {
    final newSlides = List<Slide>.from(slides);
    newSlides[_currentIndex] = updatedSlide;

    _album = _album.copyWith(
      slides: newSlides,
      updatedAt: DateTime.now().toUtc(),
    );

    notifyListeners();
    _markDirty();
  }

  Future<File?> resolveImageFile(ImageSource? source) async {
    if (source == null) return null;
    if (source.isGallery) {
      final file = File(source.path);
      return file.existsSync() ? file : null;
    }

    final albumDir = await _storageService.getAlbumDirectory(_album.name);
    final file = File(p.join(albumDir.path, source.path));
    return file.existsSync() ? file : null;
  }
}
