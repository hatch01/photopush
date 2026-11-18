import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:photopush/controllers/album_detail_controller.dart';
import 'package:photopush/controllers/settings_controller.dart';
import 'package:photopush/models/models.dart';
import 'package:photopush/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AlbumDetailController (edit mode, saving, links)', () {
    late Directory tempRootDir;
    late AlbumStorageService storageService;
    late SettingsController settings;

    Future<AlbumDetailController> build({
      required bool autoSave,
      List<Slide> slides = const [],
      ImageStorageType? albumStorage,
    }) async {
      SharedPreferences.setMockInitialValues({
        'auto_save_enabled': autoSave,
        'default_image_storage': 'gallery',
      });
      settings = SettingsController(await SharedPreferences.getInstance());
      await settings.loadSettings();

      final album = Album(
        name: 'Modes',
        slides: slides,
        imageStorage: albumStorage,
      );
      await storageService.saveAlbum(album);
      return AlbumDetailController(
        initialAlbum: album,
        storageService: storageService,
        settingsController: settings,
      );
    }

    setUp(() {
      tempRootDir = Directory.systemTemp.createTempSync('detail_modes_test_');
      storageService = AlbumStorageService(
        baseDirectoryResolver: () async => tempRootDir,
      );
    });

    tearDown(() {
      if (tempRootDir.existsSync()) tempRootDir.deleteSync(recursive: true);
    });

    test('following a pin link records history and back returns', () async {
      final controller = await build(
        autoSave: false,
        slides: [
          Slide(id: 'a', type: SlideType.comment, title: 'A'),
          Slide(id: 'b', type: SlideType.comment, title: 'B'),
          Slide(id: 'c', type: SlideType.comment, title: 'C'),
        ],
      );

      controller.navigateToSlideViaLink(2);
      expect(controller.currentIndex, 2);
      expect(controller.canGoBack, isTrue);

      controller.goBackInHistory();
      expect(controller.currentIndex, 0);
      expect(controller.canGoBack, isFalse);
    });

    test('reordering clears the link history', () async {
      final controller = await build(
        autoSave: false,
        slides: [
          Slide(id: 'a', type: SlideType.comment, title: 'A'),
          Slide(id: 'b', type: SlideType.comment, title: 'B'),
        ],
      );
      controller.navigateToSlideViaLink(1);
      await controller.reorderSlides(0, 1);
      expect(controller.canGoBack, isFalse);
    });

    test(
      'with auto-save off, edits stay unsaved until a manual save',
      () async {
        final controller = await build(
          autoSave: false,
          slides: [Slide(id: 'a', type: SlideType.comment, title: 'A')],
        );
        expect(controller.needsManualSave, isTrue);

        await controller.updateCurrentSlideTitle('Renamed');
        expect(controller.hasUnsavedChanges, isTrue);

        var onDisk = await storageService.loadAlbum('Modes');
        expect(onDisk.albumOrNull!.slides.first.title, 'A');

        await controller.forceSaveAlbum();
        expect(controller.hasUnsavedChanges, isFalse);
        onDisk = await storageService.loadAlbum('Modes');
        expect(onDisk.albumOrNull!.slides.first.title, 'Renamed');
      },
    );

    test('leaving edit mode flushes a pending auto-save', () async {
      final controller = await build(
        autoSave: true,
        slides: [Slide(id: 'a', type: SlideType.comment, title: 'A')],
      );
      await controller.setEditMode(true);
      await controller.updateCurrentSlideTitle('Edited');
      expect(controller.hasUnsavedChanges, isTrue);

      await controller.setEditMode(false);
      expect(controller.hasUnsavedChanges, isFalse);
      final onDisk = await storageService.loadAlbum('Modes');
      expect(onDisk.albumOrNull!.slides.first.title, 'Edited');
      controller.dispose();
    });

    test('album storage mode overrides the app default', () async {
      final controller = await build(autoSave: false);
      expect(controller.effectiveImageStorage, ImageStorageType.gallery);

      await controller.setAlbumImageStorage(ImageStorageType.internal);
      expect(controller.effectiveImageStorage, ImageStorageType.internal);

      await controller.setAlbumImageStorage(null);
      expect(controller.effectiveImageStorage, ImageStorageType.gallery);
    });

    test('pin toolbox starts from the settings defaults', () async {
      final controller = await build(autoSave: false);
      expect(controller.pinToolColor, settings.defaultPinColor);
      expect(controller.pinToolSize, settings.defaultPinSize);

      controller.setPinToolColor(PinColor.blue);
      controller.setPinToolSize(5);
      expect(controller.pinToolColor, PinColor.blue);
      expect(controller.pinToolSize, 3.0);
    });
  });
}
