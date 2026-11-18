import 'package:flutter_test/flutter_test.dart';
import 'package:photopush/models/models.dart';

void main() {
  group('Album.imageStorage', () {
    test('is absent from JSON when not set and parsed back as null', () {
      final album = Album(name: 'Default');
      final json = album.toJson();
      expect(json.containsKey('imageStorage'), isFalse);
      expect(Album.fromJson(json).imageStorage, isNull);
    });

    test('round-trips through JSON', () {
      final album = Album(
        name: 'Linked',
        imageStorage: ImageStorageType.gallery,
      );
      final restored = Album.fromJson(album.toJson());
      expect(restored.imageStorage, ImageStorageType.gallery);
      expect(restored, album);
    });

    test('copyWith can set and clear the override', () {
      final album = Album(name: 'A');
      final set = album.copyWith(imageStorage: ImageStorageType.internal);
      expect(set.imageStorage, ImageStorageType.internal);
      expect(set.copyWith(name: 'B').imageStorage, ImageStorageType.internal);
      expect(set.copyWith(imageStorage: null).imageStorage, isNull);
    });
  });
}
