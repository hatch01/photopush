import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/models.dart';
import '../../services/services.dart';

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({super.key, this.storageService});

  final AlbumStorageService? storageService;

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  late final AlbumStorageService _storageService;

  bool _isLoading = true;
  String? _error;
  List<AlbumDiskSpaceInfo> _albumInfos = [];

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? AlbumStorageService();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await _storageService.loadAllAlbums();
      final infos = <AlbumDiskSpaceInfo>[];

      for (final result in results) {
        if (result is AlbumLoadSuccess) {
          final info = await _storageService.getAlbumDiskSpaceInfo(
            result.albumName,
          );
          infos.add(info);
        }
      }

      if (mounted) {
        setState(() {
          _albumInfos = infos;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = context.l10n.fileManagerScanError('$e');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleCleanAlbum(
    String albumName,
    AlbumDiskSpaceInfo info,
  ) async {
    if (info.orphanCount == 0) return;
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.fileManagerCleanTitle),
        content: Text(
          l10n.fileManagerCleanBody(
            info.orphanCount,
            formatBytes(l10n, info.orphanBytes),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.fileManagerClean),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isLoading = true);
      try {
        await _storageService.purgeOrphanFiles(albumName);
        await _loadData();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.fileManagerCleaned(albumName)),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.fileManagerCleanError('$e')),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fileManagerTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.commonRefresh,
            onPressed: _isLoading ? null : _loadData,
          ),
        ],
      ),
      body: _buildBody(colorScheme),
    );
  }

  Widget _buildBody(ColorScheme colorScheme) {
    final l10n = context.l10n;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    if (_albumInfos.isEmpty) {
      return Center(child: Text(l10n.fileManagerNoAlbums));
    }

    final totalSpace = _albumInfos.fold<int>(
      0,
      (sum, info) => sum + info.totalBytes,
    );
    final totalOrphanSpace = _albumInfos.fold<int>(
      0,
      (sum, info) => sum + info.orphanBytes,
    );

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    formatBytes(l10n, totalSpace),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    l10n.fileManagerTotalSpace,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    formatBytes(l10n, totalOrphanSpace),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: totalOrphanSpace > 0 ? colorScheme.error : null,
                    ),
                  ),
                  Text(
                    l10n.fileManagerReclaimable,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: _albumInfos.length,
            itemBuilder: (context, index) {
              final info = _albumInfos[index];
              return ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(
                  info.albumName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  l10n.fileManagerImageCount(
                    info.imageCount,
                    formatBytes(l10n, info.totalBytes),
                  ),
                ),
                trailing: info.orphanCount > 0
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.error,
                          side: BorderSide(color: colorScheme.error),
                        ),
                        onPressed: () =>
                            _handleCleanAlbum(info.albumName, info),
                        icon: const Icon(
                          Icons.cleaning_services_rounded,
                          size: 18,
                        ),
                        label: Text(
                          l10n.fileManagerPurge(
                            formatBytes(l10n, info.orphanBytes),
                          ),
                        ),
                      )
                    : Icon(Icons.check_circle, color: colorScheme.primary),
              );
            },
          ),
        ),
      ],
    );
  }
}
