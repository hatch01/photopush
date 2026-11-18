import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photopush/l10n/app_localizations.dart';
import 'package:photopush/controllers/album_detail_controller.dart';
import 'package:photopush/controllers/settings_controller.dart';
import 'package:photopush/models/models.dart';
import 'package:photopush/services/services.dart';
import 'package:photopush/ui/screens/album_detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('US-2 : AlbumDetailScreen (Slides Viewing & Editing)', () {
    late Directory tempRootDir;
    late AlbumStorageService storageService;
    late Album album;
    late AlbumDetailController controller;
    late SettingsController settingsController;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'auto_save_enabled':
            false, // Disable auto-save timer to prevent test leaks
      });
      final prefs = await SharedPreferences.getInstance();
      settingsController = SettingsController(prefs);
      await settingsController.loadSettings();

      tempRootDir = Directory.systemTemp.createTempSync(
        'album_detail_ui_test_',
      );
      storageService = AlbumStorageService(
        baseDirectoryResolver: () async => tempRootDir,
      );
      album = Album(name: 'Mon Album Test');
      await storageService.saveAlbum(album);

      controller = AlbumDetailController(
        initialAlbum: album,
        storageService: storageService,
        settingsController: settingsController,
      );
    });

    tearDown(() {
      if (tempRootDir.existsSync()) {
        tempRootDir.deleteSync(recursive: true);
      }
    });

    Future<void> pumpScreen(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AlbumDetailScreen(
            album: album,
            controller: controller,
            settingsController: settingsController,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('displays empty state when album has no slides', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Empty album'), findsOneWidget);
      expect(find.text('Add a slide'), findsOneWidget);
    });

    testWidgets('adds a comment slide and displays its typography', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.tap(find.text('Add a slide'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Add a comment'), findsOneWidget);

      await tester.tap(find.text('Add a comment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('New text slide'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Comment or story'),
        'Magnifique coucher de soleil sur les fjords norvégiens.',
      );
      await tester.pump();

      await tester.tap(find.text('Add'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Slide 1'), findsOneWidget);
      expect(
        find.text('Magnifique coucher de soleil sur les fjords norvégiens.'),
        findsOneWidget,
      );
      expect(find.text('Empty album'), findsNothing);
    });

    testWidgets('modifies current slide title', (tester) async {
      await controller.addCommentSlide(commentText: 'Un commentaire');

      await pumpScreen(tester);

      expect(find.text('Slide 1'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit'));
      await tester.pump();

      await tester.tap(find.text('Slide 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Edit title'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).last,
        'Journée Inoubliable',
      );
      await tester.pump();

      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Journée Inoubliable'), findsOneWidget);
      expect(find.text('Slide 1'), findsNothing);
    });

    testWidgets('deletes slide via AppBar action', (tester) async {
      await controller.addCommentSlide(commentText: 'Slide to delete');

      await pumpScreen(tester);

      expect(find.text('Slide to delete'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit'));
      await tester.pump();

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete slide'), findsOneWidget);

      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(find.text('Slide to delete'), findsNothing);
      expect(find.text('Empty album'), findsOneWidget);
    });
  });
}
