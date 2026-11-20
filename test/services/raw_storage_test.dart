import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:photopush/services/services.dart';

void main() {
  group('AlbumStorageService raw storage browsing', () {
    late Directory root;
    late AlbumStorageService service;

    setUp(() {
      root = Directory.systemTemp.createTempSync('raw_storage_test_');
      service = AlbumStorageService(baseDirectoryResolver: () async => root);
      Directory(p.join(root.path, 'albums', 'Trip', 'images'))
          .createSync(recursive: true);
      File(p.join(root.path, 'albums', 'Trip', 'images', 'a.jpg'))
          .writeAsBytesSync(List.filled(10, 0));
      File(p.join(root.path, 'albums', 'leftover.tmp'))
          .writeAsBytesSync([1, 2, 3]);
      File(p.join(root.path, 'outside.txt')).writeAsStringSync('user file');
    });

    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    test('lists folders first with sizes, then files', () async {
      final entries = await service.listRawEntries();
      expect(entries.map((e) => e.name), ['Trip', 'leftover.tmp']);
      expect(entries.first.isDirectory, isTrue);
      expect(entries.first.sizeInBytes, 10);
      expect(entries.last.sizeInBytes, 3);

      final inner = await service.listRawEntries('Trip');
      expect(inner.single.relativePath, 'Trip/images');
    });

    test('deletes a file and a folder', () async {
      await service.deleteRawEntry('leftover.tmp');
      expect(
        File(p.join(root.path, 'albums', 'leftover.tmp')).existsSync(),
        isFalse,
      );

      await service.deleteRawEntry('Trip');
      expect(
        Directory(p.join(root.path, 'albums', 'Trip')).existsSync(),
        isFalse,
      );
    });

    test('refuses paths outside the root and the root itself', () async {
      expect(() => service.listRawEntries('../'), throwsArgumentError);
      expect(() => service.deleteRawEntry('Trip/../..'), throwsArgumentError);
      expect(
        () => service.deleteRawEntry('../outside.txt'),
        throwsArgumentError,
      );
      expect(() => service.deleteRawEntry(''), throwsArgumentError);
      expect(root.existsSync(), isTrue);
      expect(File(p.join(root.path, 'outside.txt')).existsSync(), isTrue);
    });
  });
}
