import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photopush/l10n/app_localizations.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:photopush/controllers/album_detail_controller.dart';
import 'package:photopush/models/models.dart';
import 'package:photopush/services/services.dart';
import 'package:photopush/ui/widgets/photo_slide_view.dart';
import 'package:photopush/ui/widgets/pin_editor_dialog.dart';
import 'package:photopush/ui/widgets/pin_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:photopush/controllers/settings_controller.dart';

void main() {
  group('US-3 : PhotoSlideView (Interactive Pins Overlay)', () {
    late Directory tempRootDir;
    late AlbumStorageService storageService;
    late Album album;
    late AlbumDetailController controller;
    late File photoFile;
    late SettingsController settingsController;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'auto_save_enabled': false});
      final prefs = await SharedPreferences.getInstance();
      settingsController = SettingsController(prefs);
      await settingsController.loadSettings();

      tempRootDir = Directory.systemTemp.createTempSync('slide_ui_test_');
      storageService = AlbumStorageService(
        baseDirectoryResolver: () async => tempRootDir,
      );

      final albumDir = Directory(
        p.join(tempRootDir.path, 'albums', 'Test Punaise UI'),
      );
      albumDir.createSync(recursive: true);

      final imagesDir = Directory(p.join(albumDir.path, 'images'));
      imagesDir.createSync(recursive: true);

      photoFile = File(p.join(imagesDir.path, 'img.jpg'));
      photoFile.writeAsBytesSync(
        img.encodeJpg(img.Image(width: 800, height: 600)),
      );

      final slide1 = Slide(
        id: 's1',
        title: 'Vue 1',
        image: const ImageSource(
          storageType: ImageStorageType.internal,
          path: 'images/img.jpg',
        ),
      );

      album = Album(name: 'Test Punaise UI', slides: [slide1]);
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

    Future<void> pumpSlide(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: AnimatedBuilder(
                animation: controller,
                builder: (ctx, _) {
                  return PhotoSlideView(
                    slide: controller.currentSlide!,
                    controller: controller,
                    onToggleComment: () {},
                  );
                },
              ),
            ),
          ),
        ),
      );
      // Let the FutureBuilder complete
      await tester.pumpAndSettle();
    }

    testWidgets(
      'tapping image in edit mode opens pin editor and creates a pin',
      (tester) async {
        await controller.setEditMode(true);
        await pumpSlide(tester);

        // Let the real image decode so the pins layer gets the image's size.
        for (
          var i = 0;
          i < 20 && tester.getSize(find.byType(Image)).isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }

        expect(find.byType(PinView), findsNothing);

        final gestureDetector = find.byWidgetPredicate(
          (widget) => widget is GestureDetector && widget.onTapUp != null,
        );

        // We extract the onTapUp callback directly because tapping through
        // the Stack sometimes fails to hit the background detector in tests.
        final GestureDetector gd = tester.widget(gestureDetector.first);
        gd.onTapUp!(
          TapUpDetails(
            kind: PointerDeviceKind.touch,
            globalPosition: const Offset(400, 300),
            localPosition: const Offset(400, 300),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PinEditorDialog), findsOneWidget);
        expect(find.text('Edit pin'), findsOneWidget);

        await tester.enterText(find.byType(TextField).last, 'Bulle de texte');
        await tester.pump();

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.byType(PinView), findsOneWidget);
        expect(controller.currentSlide!.pins.length, 1);
        final createdPin = controller.currentSlide!.pins.first;

        expect(createdPin.text, 'Bulle de texte');
      },
    );

    testWidgets('tapping an existing pin opens its bubble', (tester) async {
      await controller.addPin(Pin(x: 0.5, y: 0.5, text: 'Secret !'));
      await pumpSlide(tester);

      expect(find.byType(PinView), findsOneWidget);
      expect(find.text('Secret !'), findsNothing);

      final internalPinGdFinder = find.descendant(
        of: find.byType(PinView),
        matching: find.byType(GestureDetector),
      );
      final GestureDetector internalGd = tester.widget(
        internalPinGdFinder.first,
      );
      internalGd.onTap!();

      await tester.pumpAndSettle();

      expect(find.text('Secret !'), findsOneWidget);
    });

    testWidgets('long pressing a pin opens the editor and allows deletion', (
      tester,
    ) async {
      await controller.addPin(Pin(x: 0.5, y: 0.5, text: 'To delete'));
      await pumpSlide(tester);

      expect(find.byType(PinView), findsOneWidget);

      final pinGestureFinder = find.descendant(
        of: find.byType(PinView),
        matching: find.byType(GestureDetector),
      );

      final GestureDetector pinGd = tester.widget(pinGestureFinder.first);
      pinGd.onLongPress!();

      await tester.pumpAndSettle();

      expect(find.byType(PinEditorDialog), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.byType(PinView), findsNothing);
      expect(controller.currentSlide!.pins.isEmpty, isTrue);
    });

    testWidgets('in view mode, tapping a linked pin follows it with history', (
      tester,
    ) async {
      await controller.addCommentSlide(commentText: 'Target');
      final targetId = controller.slides[1].id;
      controller.goToSlide(0);
      await controller.addPin(Pin(x: 0.5, y: 0.5, targetSlideId: targetId));
      final slide = controller.slides[0];

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: PhotoSlideView(
                slide: slide,
                controller: controller,
                onToggleComment: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final GestureDetector pinGd = tester.widget(
        find
            .descendant(
              of: find.byType(PinView),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      pinGd.onTap!();
      await tester.pump();

      expect(controller.currentIndex, 1);
      expect(controller.canGoBack, isTrue);
    });
  });
}
