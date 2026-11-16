import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photopush/l10n/app_localizations.dart';
import 'package:photopush/controllers/albums_controller.dart';
import 'package:photopush/controllers/settings_controller.dart';
import 'package:photopush/services/services.dart';
import 'package:photopush/ui/screens/albums_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('US-1 : AlbumsListScreen (UI & User Interactions)', () {
    late Directory tempRootDir;
    late AlbumStorageService storageService;
    late AlbumsController controller;
    late SettingsController settingsController;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      settingsController = SettingsController(prefs);
      await settingsController.loadSettings();

      tempRootDir = Directory.systemTemp.createTempSync('photopush_ui_test_');
      storageService = AlbumStorageService(
        baseDirectoryResolver: () async => tempRootDir,
      );
      controller = AlbumsController(storageService: storageService);
    });

    tearDown(() {
      if (tempRootDir.existsSync()) {
        tempRootDir.deleteSync(recursive: true);
      }
    });

    Future<void> pumpScreen(WidgetTester tester) async {
      await controller.loadAlbums();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AlbumsListScreen(
            controller: controller,
            settingsController: settingsController,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets(
      'displays empty state with logo and action when no albums exist',
      (tester) async {
        await pumpScreen(tester);

        expect(find.text('PhotoPush'), findsOneWidget);
        expect(find.text('No photo albums'), findsOneWidget);
        expect(find.text('Create an album'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
      },
    );

    testWidgets(
      'creates a new album through dialog and displays it in the list',
      (tester) async {
        await pumpScreen(tester);

        await tester.tap(find.text('New album'));
        await tester.pumpAndSettle();

        expect(find.text('Album name'), findsOneWidget);

        await tester.enterText(find.byType(TextField).last, 'Islande 2026');
        await tester.pump();

        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();

        expect(find.text('Islande 2026'), findsOneWidget);
        expect(find.text('0 slides'), findsOneWidget);
        expect(find.text('No photo albums'), findsNothing);
      },
    );

    testWidgets('renames an album via context menu', (tester) async {
      await controller.createAlbum('Ancien Nom');

      await pumpScreen(tester);

      expect(find.text('Ancien Nom'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      expect(find.text('Rename album'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'Nouveau Nom');
      await tester.pump();

      await tester.tap(find.text('Rename').last);
      await tester.pumpAndSettle();

      expect(find.text('Nouveau Nom'), findsOneWidget);
      expect(find.text('Ancien Nom'), findsNothing);
    });

    testWidgets('duplicates an album via context menu', (tester) async {
      await controller.createAlbum('Vacances');

      await pumpScreen(tester);

      expect(find.text('Vacances'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Duplicate'));
      await tester.pumpAndSettle();

      expect(find.text('Vacances'), findsOneWidget);
      expect(find.text('Vacances (copy)'), findsOneWidget);
    });

    testWidgets('deletes an album after confirmation', (tester) async {
      await controller.createAlbum('A Supprimer');

      await pumpScreen(tester);

      expect(find.text('A Supprimer'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete album'), findsOneWidget);

      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();

      expect(find.text('A Supprimer'), findsNothing);
      expect(find.text('No photo albums'), findsOneWidget);
    });

    testWidgets('displays warning card for corrupted album without crashing', (
      tester,
    ) async {
      await controller.createAlbum('Album Valide');

      final corruptDir = await storageService.getAlbumDirectory('Album Bogue');
      corruptDir.createSync(recursive: true);
      final corruptFile = File('${corruptDir.path}/album.json');
      corruptFile.writeAsStringSync('BROKEN_NON_JSON');

      await pumpScreen(tester);

      expect(find.text('Album Valide'), findsOneWidget);
      expect(find.text('Album Bogue'), findsOneWidget);
      expect(find.text('Unreadable / corrupted album'), findsOneWidget);
    });
  });
}
