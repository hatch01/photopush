import 'package:flutter/foundation.dart';

@immutable
class StorageEntry {
  const StorageEntry({
    required this.relativePath,
    required this.name,
    required this.isDirectory,
    required this.sizeInBytes,
    this.childCount = 0,
  });

  final String relativePath;

  final String name;

  final bool isDirectory;

  final int sizeInBytes;

  final int childCount;
}
