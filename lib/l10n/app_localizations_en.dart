// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PhotoPush';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonImport => 'Import';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get albumsSearchHint => 'Search albums...';

  @override
  String get albumsCloseSearch => 'Close search';

  @override
  String get albumsSearch => 'Search';

  @override
  String get albumsImport => 'Import an album';

  @override
  String get albumsFileManager => 'Storage';

  @override
  String get albumsSettings => 'Settings';

  @override
  String get albumsNewAlbum => 'New album';

  @override
  String albumsNoSearchResults(String query) {
    return 'No album found for \"$query\"';
  }

  @override
  String albumsCreated(String name) {
    return 'Album \"$name\" created.';
  }

  @override
  String albumsCreateError(String error) {
    return 'Could not create the album: $error';
  }

  @override
  String albumsRenamed(String name) {
    return 'Album renamed to \"$name\".';
  }

  @override
  String albumsRenameError(String error) {
    return 'Could not rename the album: $error';
  }

  @override
  String albumsDuplicated(String name) {
    return 'Album duplicated: \"$name\".';
  }

  @override
  String albumsDuplicateError(String error) {
    return 'Could not duplicate the album: $error';
  }

  @override
  String albumsDeleted(String name) {
    return 'Album \"$name\" deleted.';
  }

  @override
  String albumsDeleteError(String error) {
    return 'Could not delete the album: $error';
  }

  @override
  String get albumsExportPreparing => 'Preparing the archive...';

  @override
  String albumsExportShareText(String name) {
    return 'Here is my PhotoPush album: $name';
  }

  @override
  String albumsExportError(String error) {
    return 'Could not export the album: $error';
  }

  @override
  String albumsLoadError(String error) {
    return 'Could not load the albums: $error';
  }

  @override
  String get albumsImporting => 'Importing...';

  @override
  String get albumsImportConflictTitle => 'Name already taken';

  @override
  String get albumsImportConflictBody =>
      'An album with this name already exists. Enter a new name to import this copy:';

  @override
  String albumsImported(String name) {
    return 'Album \"$name\" imported.';
  }

  @override
  String get albumsImportInvalid =>
      'Error: the archive is invalid or corrupted.';

  @override
  String get emptyAlbumsTitle => 'No photo albums';

  @override
  String get emptyAlbumsBody =>
      'Create your first album to organize your photos, add comments and place interactive pins on them.';

  @override
  String get emptyAlbumsCreate => 'Create an album';

  @override
  String albumCardSlideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slides',
      one: '1 slide',
    );
    return '$_temp0';
  }

  @override
  String get albumCardOptions => 'Album options';

  @override
  String get albumCardRename => 'Rename';

  @override
  String get albumCardDuplicate => 'Duplicate';

  @override
  String get albumCardExport => 'Export (.photopush)';

  @override
  String get albumCardCorrupted => 'Unreadable / corrupted album';

  @override
  String get albumCardCorruptedDetail => 'Invalid album.json file';

  @override
  String get createAlbumTitle => 'New album';

  @override
  String get createAlbumLabel => 'Album name';

  @override
  String get createAlbumHint => 'e.g. Trip to Iceland';

  @override
  String get createAlbumSubmit => 'Create';

  @override
  String get albumNameEmpty => 'Please enter an album name.';

  @override
  String get albumNameTooLong => 'The name cannot exceed 80 characters.';

  @override
  String get albumNameForbiddenChars =>
      'Forbidden characters: / \\ : * ? \" < > |';

  @override
  String get albumNameTaken => 'An album with this name already exists.';

  @override
  String get renameAlbumTitle => 'Rename album';

  @override
  String get renameAlbumLabel => 'New name';

  @override
  String get renameAlbumSubmit => 'Rename';

  @override
  String get deleteAlbumTitle => 'Delete album';

  @override
  String deleteAlbumBody(String name) {
    return 'Permanently delete the album \"$name\" with all its photos and pins? This cannot be undone.';
  }

  @override
  String get deleteAlbumConfirm => 'Delete permanently';

  @override
  String detailSlideCounter(int current, int total) {
    return 'Slide $current / $total';
  }

  @override
  String detailDefaultSlideTitle(int number) {
    return 'Slide $number';
  }

  @override
  String get detailFullscreen => 'Fullscreen';

  @override
  String get detailShowPhoto => 'Show photo';

  @override
  String get detailShowComment => 'Show comment';

  @override
  String get detailSlideOptions => 'Slide options';

  @override
  String get detailGoTo => 'Go to...';

  @override
  String get detailReorder => 'Reorder';

  @override
  String get detailAlbumSettings => 'Album settings';

  @override
  String get detailEnterEditMode => 'Edit';

  @override
  String get detailExitEditMode => 'Done editing';

  @override
  String get detailEditModeBanner =>
      'Edit mode: tap the photo to place a pin, tap a pin to edit it.';

  @override
  String get detailSave => 'Save';

  @override
  String get detailSaved => 'Album saved.';

  @override
  String get detailUnsavedTitle => 'Unsaved changes';

  @override
  String get detailUnsavedBody =>
      'This album has changes that are not saved yet.';

  @override
  String get detailBack => 'Back';

  @override
  String get detailPrevious => 'Previous slide';

  @override
  String get detailNext => 'Next slide';

  @override
  String get detailAdd => 'Add';

  @override
  String get detailEmptyTitle => 'Empty album';

  @override
  String get detailEmptyBody =>
      'Add a first photo or a comment slide to bring this album to life.';

  @override
  String get detailAddSlide => 'Add a slide';

  @override
  String get newCommentSlideTitle => 'New text slide';

  @override
  String get slideTitleOptional => 'Title (optional)';

  @override
  String get commentFieldLabel => 'Comment or story';

  @override
  String get commentFieldHint => 'Type your text here...';

  @override
  String get editTitleTitle => 'Edit title';

  @override
  String get editTitleLabel => 'Slide title';

  @override
  String get editCommentTitle => 'Edit comment';

  @override
  String get editCommentLabel => 'Comment';

  @override
  String get deleteSlideTitle => 'Delete slide';

  @override
  String get deleteSlideBody =>
      'Delete this slide? Its pins will be deleted too.';

  @override
  String deleteSlideBodyWithLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pins on other slides link',
      one: '1 pin on another slide links',
    );
    return 'Delete this slide?\n\nWarning: $_temp0 to it. Those links will be broken.';
  }

  @override
  String get albumSettingsTitle => 'Album settings';

  @override
  String get albumSettingsStorage => 'Photo import mode';

  @override
  String get albumSettingsStorageHelp =>
      'Overrides the app default for this album.';

  @override
  String get storageUseAppDefault => 'App default';

  @override
  String get storageCopy => 'Copy into the app';

  @override
  String get storageGalleryLink => 'Gallery link';

  @override
  String get addSlideTitle => 'Add a slide';

  @override
  String get addSlideCamera => 'Take a photo';

  @override
  String get addSlideCameraHelp => 'Use your phone\'s camera';

  @override
  String get addSlideGallery => 'Choose from gallery';

  @override
  String get addSlideGalleryHelp => 'Pick an existing photo';

  @override
  String get addSlideComment => 'Add a comment';

  @override
  String get addSlideCommentHelp => 'Text-only slide';

  @override
  String get addSlideStoreInApp => 'Copy the image into the app';

  @override
  String get addSlideStoreInAppHelp =>
      'Recommended for portability and offline use (max 2048 px)';

  @override
  String get commentEmpty => 'No text yet. Tap to add a comment.';

  @override
  String commentTooLong(int count) {
    return '$count characters (more than the recommended 350)';
  }

  @override
  String get commentAdd => 'Add text';

  @override
  String get commentEdit => 'Edit comment';

  @override
  String get photoNotFound => 'Image not found';

  @override
  String get photoNotFoundGallery =>
      'The photo linked from the gallery was moved or deleted from the phone.';

  @override
  String get photoNotFoundInternal => 'The album\'s image file is missing.';

  @override
  String get photoReassociate => 'Re-associate an image';

  @override
  String get photoStoredLocally => 'Local copy';

  @override
  String get photoGalleryLink => 'Gallery link';

  @override
  String get photoHidePins => 'Hide pins';

  @override
  String get photoShowPins => 'Show pins';

  @override
  String get photoReadComment => 'Read comment';

  @override
  String get pinToolboxColor => 'Pin color';

  @override
  String get pinToolboxSize => 'Pin size';

  @override
  String get pinEditorTitle => 'Edit pin';

  @override
  String get pinEditorColor => 'Color:';

  @override
  String get pinEditorSize => 'Size:';

  @override
  String get pinEditorText => 'Bubble text (optional)';

  @override
  String get pinEditorLink => 'Link to another slide';

  @override
  String get pinColorBlack => 'Black';

  @override
  String get pinColorWhite => 'White';

  @override
  String get pinColorGreen => 'Green';

  @override
  String get pinColorYellow => 'Yellow';

  @override
  String get pinColorBlue => 'Blue';

  @override
  String get pinColorPurple => 'Purple';

  @override
  String get gotoTitle => 'Go to slide...';

  @override
  String get reorderTitle => 'Reorder slides';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeHelp => 'Light, dark or system';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsMediaStorage => 'Media & storage';

  @override
  String get settingsAutoSave => 'Auto-save';

  @override
  String get settingsAutoSaveHelp =>
      'Save automatically after 1.5 s of inactivity. When off, use the Save button.';

  @override
  String get settingsImportMode => 'Photo import (default)';

  @override
  String get settingsImportModeHelp =>
      'Copy into the app or keep a gallery link.';

  @override
  String get settingsPinDefaults => 'Default pins';

  @override
  String get settingsPinColor => 'Default color';

  @override
  String get settingsPinSize => 'Default size';

  @override
  String get settingsRemote => 'Remote';

  @override
  String get settingsSync => 'Sync with a remote repository';

  @override
  String get settingsSyncHelp => 'Prototype: S3-compatible storage';

  @override
  String get syncTitle => 'Remote sync';

  @override
  String get syncPrototypeBanner =>
      'Prototype: remote sync is not available yet. This screen shows how it will work.';

  @override
  String get syncServerSection => 'S3-compatible server';

  @override
  String get syncEndpoint => 'Endpoint';

  @override
  String get syncBucket => 'Bucket';

  @override
  String get syncRegion => 'Region';

  @override
  String get syncAccessKey => 'Access key';

  @override
  String get syncSecretKey => 'Secret key';

  @override
  String get syncKeysNote =>
      'Keys will be stored in the device keychain, never in plain text.';

  @override
  String get syncRemoteAlbums => 'Remote albums';

  @override
  String get syncNoRemoteAlbums => 'Not connected to a remote repository.';

  @override
  String get syncPush => 'Push';

  @override
  String get syncPull => 'Pull';

  @override
  String get fileManagerTitle => 'Storage';

  @override
  String get fileManagerAlbumsTab => 'Albums';

  @override
  String get fileManagerRawTab => 'All files';

  @override
  String fileManagerScanError(String error) {
    return 'Could not analyze the files: $error';
  }

  @override
  String get fileManagerNoAlbums => 'No valid album found.';

  @override
  String get fileManagerTotalSpace => 'Total space';

  @override
  String get fileManagerReclaimable => 'Reclaimable';

  @override
  String fileManagerImageCount(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0 • $size';
  }

  @override
  String fileManagerPurge(String size) {
    return 'Purge ($size)';
  }

  @override
  String get fileManagerCleanTitle => 'Clean album';

  @override
  String fileManagerCleanBody(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unused files',
      one: '1 unused file',
    );
    return 'Permanently delete $_temp0?\nSpace freed: $size';
  }

  @override
  String get fileManagerClean => 'Clean';

  @override
  String fileManagerCleaned(String name) {
    return 'Album \"$name\" cleaned.';
  }

  @override
  String fileManagerCleanError(String error) {
    return 'Could not clean the album: $error';
  }

  @override
  String get rawEmptyFolder => 'This folder is empty.';

  @override
  String rawFolderItems(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 • $size';
  }

  @override
  String rawDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get rawDeleteFileBody =>
      'This file will be permanently deleted. This cannot be undone.';

  @override
  String get rawDeleteFolderBody =>
      'This folder and everything in it will be permanently deleted. This cannot be undone.';

  @override
  String rawDeleted(String name) {
    return '\"$name\" deleted.';
  }

  @override
  String rawDeleteError(String error) {
    return 'Could not delete: $error';
  }

  @override
  String get rawUp => 'Parent folder';

  @override
  String sizeBytes(String value) {
    return '$value B';
  }

  @override
  String sizeKilobytes(String value) {
    return '$value KB';
  }

  @override
  String sizeMegabytes(String value) {
    return '$value MB';
  }
}
