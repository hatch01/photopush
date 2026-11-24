import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PhotoPush'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get commonImport;

  /// No description provided for @commonDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commonDiscard;

  /// No description provided for @albumsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search albums...'**
  String get albumsSearchHint;

  /// No description provided for @albumsCloseSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get albumsCloseSearch;

  /// No description provided for @albumsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get albumsSearch;

  /// No description provided for @albumsImport.
  ///
  /// In en, this message translates to:
  /// **'Import an album'**
  String get albumsImport;

  /// No description provided for @albumsFileManager.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get albumsFileManager;

  /// No description provided for @albumsSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get albumsSettings;

  /// No description provided for @albumsNewAlbum.
  ///
  /// In en, this message translates to:
  /// **'New album'**
  String get albumsNewAlbum;

  /// No description provided for @albumsNoSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No album found for \"{query}\"'**
  String albumsNoSearchResults(String query);

  /// No description provided for @albumsCreated.
  ///
  /// In en, this message translates to:
  /// **'Album \"{name}\" created.'**
  String albumsCreated(String name);

  /// No description provided for @albumsCreateError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the album: {error}'**
  String albumsCreateError(String error);

  /// No description provided for @albumsRenamed.
  ///
  /// In en, this message translates to:
  /// **'Album renamed to \"{name}\".'**
  String albumsRenamed(String name);

  /// No description provided for @albumsRenameError.
  ///
  /// In en, this message translates to:
  /// **'Could not rename the album: {error}'**
  String albumsRenameError(String error);

  /// No description provided for @albumsDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Album duplicated: \"{name}\".'**
  String albumsDuplicated(String name);

  /// No description provided for @albumsDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'Could not duplicate the album: {error}'**
  String albumsDuplicateError(String error);

  /// No description provided for @albumsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Album \"{name}\" deleted.'**
  String albumsDeleted(String name);

  /// No description provided for @albumsDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the album: {error}'**
  String albumsDeleteError(String error);

  /// No description provided for @albumsExportPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the archive...'**
  String get albumsExportPreparing;

  /// No description provided for @albumsExportShareText.
  ///
  /// In en, this message translates to:
  /// **'Here is my PhotoPush album: {name}'**
  String albumsExportShareText(String name);

  /// No description provided for @albumsExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not export the album: {error}'**
  String albumsExportError(String error);

  /// No description provided for @albumsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the albums: {error}'**
  String albumsLoadError(String error);

  /// No description provided for @albumsImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get albumsImporting;

  /// No description provided for @albumsImportConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Name already taken'**
  String get albumsImportConflictTitle;

  /// No description provided for @albumsImportConflictBody.
  ///
  /// In en, this message translates to:
  /// **'An album with this name already exists. Enter a new name to import this copy:'**
  String get albumsImportConflictBody;

  /// No description provided for @albumsImported.
  ///
  /// In en, this message translates to:
  /// **'Album \"{name}\" imported.'**
  String albumsImported(String name);

  /// No description provided for @albumsImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Error: the archive is invalid or corrupted.'**
  String get albumsImportInvalid;

  /// No description provided for @emptyAlbumsTitle.
  ///
  /// In en, this message translates to:
  /// **'No photo albums'**
  String get emptyAlbumsTitle;

  /// No description provided for @emptyAlbumsBody.
  ///
  /// In en, this message translates to:
  /// **'Create your first album to organize your photos, add comments and place interactive pins on them.'**
  String get emptyAlbumsBody;

  /// No description provided for @emptyAlbumsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create an album'**
  String get emptyAlbumsCreate;

  /// No description provided for @albumCardSlideCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slide} other{{count} slides}}'**
  String albumCardSlideCount(int count);

  /// No description provided for @albumCardOptions.
  ///
  /// In en, this message translates to:
  /// **'Album options'**
  String get albumCardOptions;

  /// No description provided for @albumCardRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get albumCardRename;

  /// No description provided for @albumCardDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get albumCardDuplicate;

  /// No description provided for @albumCardExport.
  ///
  /// In en, this message translates to:
  /// **'Export (.photopush)'**
  String get albumCardExport;

  /// No description provided for @albumCardCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Unreadable / corrupted album'**
  String get albumCardCorrupted;

  /// No description provided for @albumCardCorruptedDetail.
  ///
  /// In en, this message translates to:
  /// **'Invalid album.json file'**
  String get albumCardCorruptedDetail;

  /// No description provided for @createAlbumTitle.
  ///
  /// In en, this message translates to:
  /// **'New album'**
  String get createAlbumTitle;

  /// No description provided for @createAlbumLabel.
  ///
  /// In en, this message translates to:
  /// **'Album name'**
  String get createAlbumLabel;

  /// No description provided for @createAlbumHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Trip to Iceland'**
  String get createAlbumHint;

  /// No description provided for @createAlbumSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createAlbumSubmit;

  /// No description provided for @albumNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter an album name.'**
  String get albumNameEmpty;

  /// No description provided for @albumNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The name cannot exceed 80 characters.'**
  String get albumNameTooLong;

  /// No description provided for @albumNameForbiddenChars.
  ///
  /// In en, this message translates to:
  /// **'Forbidden characters: / \\ : * ? \" < > |'**
  String get albumNameForbiddenChars;

  /// No description provided for @albumNameTaken.
  ///
  /// In en, this message translates to:
  /// **'An album with this name already exists.'**
  String get albumNameTaken;

  /// No description provided for @renameAlbumTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename album'**
  String get renameAlbumTitle;

  /// No description provided for @renameAlbumLabel.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get renameAlbumLabel;

  /// No description provided for @renameAlbumSubmit.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameAlbumSubmit;

  /// No description provided for @deleteAlbumTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete album'**
  String get deleteAlbumTitle;

  /// No description provided for @deleteAlbumBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete the album \"{name}\" with all its photos and pins? This cannot be undone.'**
  String deleteAlbumBody(String name);

  /// No description provided for @deleteAlbumConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAlbumConfirm;

  /// No description provided for @detailSlideCounter.
  ///
  /// In en, this message translates to:
  /// **'Slide {current} / {total}'**
  String detailSlideCounter(int current, int total);

  /// No description provided for @detailDefaultSlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Slide {number}'**
  String detailDefaultSlideTitle(int number);

  /// No description provided for @detailFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get detailFullscreen;

  /// No description provided for @detailShowPhoto.
  ///
  /// In en, this message translates to:
  /// **'Show photo'**
  String get detailShowPhoto;

  /// No description provided for @detailShowComment.
  ///
  /// In en, this message translates to:
  /// **'Show comment'**
  String get detailShowComment;

  /// No description provided for @detailSlideOptions.
  ///
  /// In en, this message translates to:
  /// **'Slide options'**
  String get detailSlideOptions;

  /// No description provided for @detailGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to...'**
  String get detailGoTo;

  /// No description provided for @detailReorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get detailReorder;

  /// No description provided for @detailAlbumSettings.
  ///
  /// In en, this message translates to:
  /// **'Album settings'**
  String get detailAlbumSettings;

  /// No description provided for @detailEnterEditMode.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get detailEnterEditMode;

  /// No description provided for @detailExitEditMode.
  ///
  /// In en, this message translates to:
  /// **'Done editing'**
  String get detailExitEditMode;

  /// No description provided for @detailEditModeBanner.
  ///
  /// In en, this message translates to:
  /// **'Edit mode: tap the photo to place a pin, tap a pin to edit it.'**
  String get detailEditModeBanner;

  /// No description provided for @detailSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get detailSave;

  /// No description provided for @detailSaved.
  ///
  /// In en, this message translates to:
  /// **'Album saved.'**
  String get detailSaved;

  /// No description provided for @detailUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get detailUnsavedTitle;

  /// No description provided for @detailUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'This album has changes that are not saved yet.'**
  String get detailUnsavedBody;

  /// No description provided for @detailBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get detailBack;

  /// No description provided for @detailPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous slide'**
  String get detailPrevious;

  /// No description provided for @detailNext.
  ///
  /// In en, this message translates to:
  /// **'Next slide'**
  String get detailNext;

  /// No description provided for @detailAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get detailAdd;

  /// No description provided for @detailEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty album'**
  String get detailEmptyTitle;

  /// No description provided for @detailEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a first photo or a comment slide to bring this album to life.'**
  String get detailEmptyBody;

  /// No description provided for @detailAddSlide.
  ///
  /// In en, this message translates to:
  /// **'Add a slide'**
  String get detailAddSlide;

  /// No description provided for @newCommentSlideTitle.
  ///
  /// In en, this message translates to:
  /// **'New text slide'**
  String get newCommentSlideTitle;

  /// No description provided for @slideTitleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get slideTitleOptional;

  /// No description provided for @commentFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment or story'**
  String get commentFieldLabel;

  /// No description provided for @commentFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Type your text here...'**
  String get commentFieldHint;

  /// No description provided for @editTitleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit title'**
  String get editTitleTitle;

  /// No description provided for @editTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Slide title'**
  String get editTitleLabel;

  /// No description provided for @editCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get editCommentTitle;

  /// No description provided for @editCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get editCommentLabel;

  /// No description provided for @deleteSlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete slide'**
  String get deleteSlideTitle;

  /// No description provided for @deleteSlideBody.
  ///
  /// In en, this message translates to:
  /// **'Delete this slide? Its pins will be deleted too.'**
  String get deleteSlideBody;

  /// No description provided for @deleteSlideBodyWithLinks.
  ///
  /// In en, this message translates to:
  /// **'Delete this slide?\n\nWarning: {count, plural, =1{1 pin on another slide links} other{{count} pins on other slides link}} to it. Those links will be broken.'**
  String deleteSlideBodyWithLinks(int count);

  /// No description provided for @albumSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Album settings'**
  String get albumSettingsTitle;

  /// No description provided for @albumSettingsStorage.
  ///
  /// In en, this message translates to:
  /// **'Photo import mode'**
  String get albumSettingsStorage;

  /// No description provided for @albumSettingsStorageHelp.
  ///
  /// In en, this message translates to:
  /// **'Overrides the app default for this album.'**
  String get albumSettingsStorageHelp;

  /// No description provided for @storageUseAppDefault.
  ///
  /// In en, this message translates to:
  /// **'App default'**
  String get storageUseAppDefault;

  /// No description provided for @storageCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy into the app'**
  String get storageCopy;

  /// No description provided for @storageGalleryLink.
  ///
  /// In en, this message translates to:
  /// **'Gallery link'**
  String get storageGalleryLink;

  /// No description provided for @addSlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a slide'**
  String get addSlideTitle;

  /// No description provided for @addSlideCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get addSlideCamera;

  /// No description provided for @addSlideCameraHelp.
  ///
  /// In en, this message translates to:
  /// **'Use your phone\'s camera'**
  String get addSlideCameraHelp;

  /// No description provided for @addSlideGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get addSlideGallery;

  /// No description provided for @addSlideGalleryHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick an existing photo'**
  String get addSlideGalleryHelp;

  /// No description provided for @addSlideComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get addSlideComment;

  /// No description provided for @addSlideCommentHelp.
  ///
  /// In en, this message translates to:
  /// **'Text-only slide'**
  String get addSlideCommentHelp;

  /// No description provided for @addSlideStoreInApp.
  ///
  /// In en, this message translates to:
  /// **'Copy the image into the app'**
  String get addSlideStoreInApp;

  /// No description provided for @addSlideStoreInAppHelp.
  ///
  /// In en, this message translates to:
  /// **'Recommended for portability and offline use (max 2048 px)'**
  String get addSlideStoreInAppHelp;

  /// No description provided for @commentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No text yet. Tap to add a comment.'**
  String get commentEmpty;

  /// No description provided for @commentTooLong.
  ///
  /// In en, this message translates to:
  /// **'{count} characters (more than the recommended 350)'**
  String commentTooLong(int count);

  /// No description provided for @commentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get commentAdd;

  /// No description provided for @commentEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get commentEdit;

  /// No description provided for @photoNotFound.
  ///
  /// In en, this message translates to:
  /// **'Image not found'**
  String get photoNotFound;

  /// No description provided for @photoNotFoundGallery.
  ///
  /// In en, this message translates to:
  /// **'The photo linked from the gallery was moved or deleted from the phone.'**
  String get photoNotFoundGallery;

  /// No description provided for @photoNotFoundInternal.
  ///
  /// In en, this message translates to:
  /// **'The album\'s image file is missing.'**
  String get photoNotFoundInternal;

  /// No description provided for @photoReassociate.
  ///
  /// In en, this message translates to:
  /// **'Re-associate an image'**
  String get photoReassociate;

  /// No description provided for @photoStoredLocally.
  ///
  /// In en, this message translates to:
  /// **'Local copy'**
  String get photoStoredLocally;

  /// No description provided for @photoGalleryLink.
  ///
  /// In en, this message translates to:
  /// **'Gallery link'**
  String get photoGalleryLink;

  /// No description provided for @photoHidePins.
  ///
  /// In en, this message translates to:
  /// **'Hide pins'**
  String get photoHidePins;

  /// No description provided for @photoShowPins.
  ///
  /// In en, this message translates to:
  /// **'Show pins'**
  String get photoShowPins;

  /// No description provided for @photoReadComment.
  ///
  /// In en, this message translates to:
  /// **'Read comment'**
  String get photoReadComment;

  /// No description provided for @pinToolboxColor.
  ///
  /// In en, this message translates to:
  /// **'Pin color'**
  String get pinToolboxColor;

  /// No description provided for @pinToolboxSize.
  ///
  /// In en, this message translates to:
  /// **'Pin size'**
  String get pinToolboxSize;

  /// No description provided for @pinEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit pin'**
  String get pinEditorTitle;

  /// No description provided for @pinEditorColor.
  ///
  /// In en, this message translates to:
  /// **'Color:'**
  String get pinEditorColor;

  /// No description provided for @pinEditorSize.
  ///
  /// In en, this message translates to:
  /// **'Size:'**
  String get pinEditorSize;

  /// No description provided for @pinEditorText.
  ///
  /// In en, this message translates to:
  /// **'Bubble text (optional)'**
  String get pinEditorText;

  /// No description provided for @pinEditorLink.
  ///
  /// In en, this message translates to:
  /// **'Link to another slide'**
  String get pinEditorLink;

  /// No description provided for @pinColorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get pinColorBlack;

  /// No description provided for @pinColorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get pinColorWhite;

  /// No description provided for @pinColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get pinColorGreen;

  /// No description provided for @pinColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get pinColorYellow;

  /// No description provided for @pinColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get pinColorBlue;

  /// No description provided for @pinColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get pinColorPurple;

  /// No description provided for @gotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to slide...'**
  String get gotoTitle;

  /// No description provided for @reorderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reorder slides'**
  String get reorderTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeHelp.
  ///
  /// In en, this message translates to:
  /// **'Light, dark or system'**
  String get settingsThemeHelp;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsMediaStorage.
  ///
  /// In en, this message translates to:
  /// **'Media & storage'**
  String get settingsMediaStorage;

  /// No description provided for @settingsAutoSave.
  ///
  /// In en, this message translates to:
  /// **'Auto-save'**
  String get settingsAutoSave;

  /// No description provided for @settingsAutoSaveHelp.
  ///
  /// In en, this message translates to:
  /// **'Save automatically after 1.5 s of inactivity. When off, use the Save button.'**
  String get settingsAutoSaveHelp;

  /// No description provided for @settingsImportMode.
  ///
  /// In en, this message translates to:
  /// **'Photo import (default)'**
  String get settingsImportMode;

  /// No description provided for @settingsImportModeHelp.
  ///
  /// In en, this message translates to:
  /// **'Copy into the app or keep a gallery link.'**
  String get settingsImportModeHelp;

  /// No description provided for @settingsPinDefaults.
  ///
  /// In en, this message translates to:
  /// **'Default pins'**
  String get settingsPinDefaults;

  /// No description provided for @settingsPinColor.
  ///
  /// In en, this message translates to:
  /// **'Default color'**
  String get settingsPinColor;

  /// No description provided for @settingsPinSize.
  ///
  /// In en, this message translates to:
  /// **'Default size'**
  String get settingsPinSize;

  /// No description provided for @settingsRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get settingsRemote;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync with a remote repository'**
  String get settingsSync;

  /// No description provided for @settingsSyncHelp.
  ///
  /// In en, this message translates to:
  /// **'Prototype: S3-compatible storage'**
  String get settingsSyncHelp;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote sync'**
  String get syncTitle;

  /// No description provided for @syncPrototypeBanner.
  ///
  /// In en, this message translates to:
  /// **'Prototype: remote sync is not available yet. This screen shows how it will work.'**
  String get syncPrototypeBanner;

  /// No description provided for @syncServerSection.
  ///
  /// In en, this message translates to:
  /// **'S3-compatible server'**
  String get syncServerSection;

  /// No description provided for @syncEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get syncEndpoint;

  /// No description provided for @syncBucket.
  ///
  /// In en, this message translates to:
  /// **'Bucket'**
  String get syncBucket;

  /// No description provided for @syncRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get syncRegion;

  /// No description provided for @syncAccessKey.
  ///
  /// In en, this message translates to:
  /// **'Access key'**
  String get syncAccessKey;

  /// No description provided for @syncSecretKey.
  ///
  /// In en, this message translates to:
  /// **'Secret key'**
  String get syncSecretKey;

  /// No description provided for @syncKeysNote.
  ///
  /// In en, this message translates to:
  /// **'Keys will be stored in the device keychain, never in plain text.'**
  String get syncKeysNote;

  /// No description provided for @syncRemoteAlbums.
  ///
  /// In en, this message translates to:
  /// **'Remote albums'**
  String get syncRemoteAlbums;

  /// No description provided for @syncNoRemoteAlbums.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a remote repository.'**
  String get syncNoRemoteAlbums;

  /// No description provided for @syncPush.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get syncPush;

  /// No description provided for @syncPull.
  ///
  /// In en, this message translates to:
  /// **'Pull'**
  String get syncPull;

  /// No description provided for @fileManagerTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get fileManagerTitle;

  /// No description provided for @fileManagerAlbumsTab.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get fileManagerAlbumsTab;

  /// No description provided for @fileManagerRawTab.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get fileManagerRawTab;

  /// No description provided for @fileManagerScanError.
  ///
  /// In en, this message translates to:
  /// **'Could not analyze the files: {error}'**
  String fileManagerScanError(String error);

  /// No description provided for @fileManagerNoAlbums.
  ///
  /// In en, this message translates to:
  /// **'No valid album found.'**
  String get fileManagerNoAlbums;

  /// No description provided for @fileManagerTotalSpace.
  ///
  /// In en, this message translates to:
  /// **'Total space'**
  String get fileManagerTotalSpace;

  /// No description provided for @fileManagerReclaimable.
  ///
  /// In en, this message translates to:
  /// **'Reclaimable'**
  String get fileManagerReclaimable;

  /// No description provided for @fileManagerImageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}} • {size}'**
  String fileManagerImageCount(int count, String size);

  /// No description provided for @fileManagerPurge.
  ///
  /// In en, this message translates to:
  /// **'Purge ({size})'**
  String fileManagerPurge(String size);

  /// No description provided for @fileManagerCleanTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean album'**
  String get fileManagerCleanTitle;

  /// No description provided for @fileManagerCleanBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete {count, plural, =1{1 unused file} other{{count} unused files}}?\nSpace freed: {size}'**
  String fileManagerCleanBody(int count, String size);

  /// No description provided for @fileManagerClean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get fileManagerClean;

  /// No description provided for @fileManagerCleaned.
  ///
  /// In en, this message translates to:
  /// **'Album \"{name}\" cleaned.'**
  String fileManagerCleaned(String name);

  /// No description provided for @fileManagerCleanError.
  ///
  /// In en, this message translates to:
  /// **'Could not clean the album: {error}'**
  String fileManagerCleanError(String error);

  /// No description provided for @rawEmptyFolder.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get rawEmptyFolder;

  /// No description provided for @rawFolderItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} • {size}'**
  String rawFolderItems(int count, String size);

  /// No description provided for @rawDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String rawDeleteTitle(String name);

  /// No description provided for @rawDeleteFileBody.
  ///
  /// In en, this message translates to:
  /// **'This file will be permanently deleted. This cannot be undone.'**
  String get rawDeleteFileBody;

  /// No description provided for @rawDeleteFolderBody.
  ///
  /// In en, this message translates to:
  /// **'This folder and everything in it will be permanently deleted. This cannot be undone.'**
  String get rawDeleteFolderBody;

  /// No description provided for @rawDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted.'**
  String rawDeleted(String name);

  /// No description provided for @rawDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete: {error}'**
  String rawDeleteError(String error);

  /// No description provided for @rawUp.
  ///
  /// In en, this message translates to:
  /// **'Parent folder'**
  String get rawUp;

  /// No description provided for @sizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{value} B'**
  String sizeBytes(String value);

  /// No description provided for @sizeKilobytes.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String sizeKilobytes(String value);

  /// No description provided for @sizeMegabytes.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String sizeMegabytes(String value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
