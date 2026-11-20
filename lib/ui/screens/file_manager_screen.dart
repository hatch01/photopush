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
  final GlobalKey<_RawStorageViewState> _rawKey = GlobalKey();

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

  Future<void> _refreshAll() async {
    await _loadData();
    await _rawKey.currentState?.reload();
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
        await _refreshAll();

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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.fileManagerTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: l10n.commonRefresh,
              onPressed: _isLoading ? null : _refreshAll,
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.fileManagerAlbumsTab),
              Tab(text: l10n.fileManagerRawTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAlbumsTab(colorScheme),
            _RawStorageView(
              key: _rawKey,
              storageService: _storageService,
              onChanged: _loadData,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumsTab(ColorScheme colorScheme) {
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

class _RawStorageView extends StatefulWidget {
  const _RawStorageView({
    super.key,
    required this.storageService,
    required this.onChanged,
  });

  final AlbumStorageService storageService;

  final Future<void> Function() onChanged;

  @override
  State<_RawStorageView> createState() => _RawStorageViewState();
}

class _RawStorageViewState extends State<_RawStorageView>
    with AutomaticKeepAliveClientMixin {
  String _currentPath = '';
  List<StorageEntry> _entries = const [];
  bool _isLoading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final entries = await widget.storageService.listRawEntries(_currentPath);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.fileManagerScanError('$e');
        _isLoading = false;
      });
    }
  }

  void _open(String path) {
    _currentPath = path;
    reload();
  }

  void _goUp() {
    final parts = _currentPath.split('/')..removeLast();
    _open(parts.join('/'));
  }

  Future<void> _delete(StorageEntry entry) async {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.rawDeleteTitle(entry.name)),
        content: Text(
          entry.isDirectory ? l10n.rawDeleteFolderBody : l10n.rawDeleteFileBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.storageService.deleteRawEntry(entry.relativePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.rawDeleted(entry.name)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.rawDeleteError('$e')),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    await reload();
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        ListTile(
          dense: true,
          leading: _currentPath.isEmpty
              ? const Icon(Icons.home_outlined)
              : IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: l10n.rawUp,
                  onPressed: _goUp,
                ),
          title: Text(
            '/$_currentPath',
            style: const TextStyle(fontFamily: 'monospace'),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Divider(height: 1),
        Expanded(child: _buildList(l10n, colorScheme)),
      ],
    );
  }

  Widget _buildList(AppLocalizations l10n, ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!, textAlign: TextAlign.center));
    }
    if (_entries.isEmpty) {
      return Center(child: Text(l10n.rawEmptyFolder));
    }

    return ListView.builder(
      itemCount: _entries.length,
      itemBuilder: (context, index) {
        final entry = _entries[index];
        final size = formatBytes(l10n, entry.sizeInBytes);
        return ListTile(
          leading: Icon(
            entry.isDirectory
                ? Icons.folder_outlined
                : Icons.insert_drive_file_outlined,
          ),
          title: Text(entry.name),
          subtitle: Text(
            entry.isDirectory
                ? l10n.rawFolderItems(entry.childCount, size)
                : size,
          ),
          onTap: entry.isDirectory ? () => _open(entry.relativePath) : null,
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, color: colorScheme.error),
            tooltip: l10n.commonDelete,
            onPressed: () => _delete(entry),
          ),
        );
      },
    );
  }
}
