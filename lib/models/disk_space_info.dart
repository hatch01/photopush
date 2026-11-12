import 'package:flutter/foundation.dart';

@immutable
class AlbumFileItem {
  const AlbumFileItem({
    required this.path,
    required this.name,
    required this.sizeInBytes,
    required this.isImage,
    required this.isOrphan,
  });

  final String path;

  final String name;

  final int sizeInBytes;

  final bool isImage;

  final bool isOrphan;
}

@immutable
class AlbumDiskSpaceInfo {
  const AlbumDiskSpaceInfo({
    required this.albumName,
    required this.totalBytes,
    required this.imageCount,
    required this.orphanBytes,
    required this.orphanCount,
    required this.files,
  });

  final String albumName;

  final int totalBytes;

  final int imageCount;

  /// Disk space consumed by unreferenced orphan images and `.tmp` files.
  final int orphanBytes;

  final int orphanCount;

  final List<AlbumFileItem> files;
}
