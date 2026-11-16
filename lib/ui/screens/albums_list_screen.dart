import 'package:flutter/material.dart';

import '../../controllers/albums_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../services/services.dart';
import '../widgets/album_card.dart';
import '../widgets/create_album_dialog.dart';
import '../widgets/delete_album_dialog.dart';
import '../widgets/empty_albums_view.dart';
import '../widgets/rename_album_dialog.dart';
import 'album_detail_screen.dart';
import 'file_manager_screen.dart';
import 'settings_screen.dart';
import '../../l10n/l10n.dart';

class AlbumsListScreen extends StatefulWidget {
  const AlbumsListScreen({
    super.key,
    this.controller,
    required this.settingsController,
  });

  final AlbumsController? controller;
  final SettingsController settingsController;

  @override
  State<AlbumsListScreen> createState() => _AlbumsListScreenState();
}

class _AlbumsListScreenState extends State<AlbumsListScreen> {
  late final AlbumsController _controller;
  bool _isSearchOpen = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AlbumsController();
    if (widget.controller == null) {
      _controller.loadAlbums();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleCreateAlbum() async {
    final existingNames = _controller.allAlbums.map((a) => a.albumName).toSet();

    final String? newName = await showDialog<String>(
      context: context,
      builder: (ctx) => CreateAlbumDialog(existingAlbumNames: existingNames),
    );

    if (newName != null && mounted) {
      try {
        final album = await _controller.createAlbum(newName);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsCreated(album.name)),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsCreateError('$e')),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleRenameAlbum(String currentName) async {
    final existingNames = _controller.allAlbums.map((a) => a.albumName).toSet();

    final String? newName = await showDialog<String>(
      context: context,
      builder: (ctx) => RenameAlbumDialog(
        currentName: currentName,
        existingAlbumNames: existingNames,
      ),
    );

    if (newName != null && newName != currentName && mounted) {
      try {
        await _controller.renameAlbum(currentName, newName);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsRenamed(newName)),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsRenameError('$e')),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleDuplicateAlbum(String albumName) async {
    try {
      final copy = await _controller.duplicateAlbum(albumName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.albumsDuplicated(copy.name)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.albumsDuplicateError('$e')),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleDeleteAlbum(String albumName) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => DeleteAlbumDialog(albumName: albumName),
    );

    if (confirmed == true && mounted) {
      try {
        await _controller.deleteAlbum(albumName);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsDeleted(albumName)),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsDeleteError('$e')),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleExportAlbum(String albumName) async {
    try {
      final archiveService = ArchiveService(_controller.storageService);
      final shareService = const ShareService();
      final shareText = context.l10n.albumsExportShareText(albumName);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.albumsExportPreparing),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );

      final archiveFile = await archiveService.createArchive(albumName);

      await shareService.shareFile(archiveFile, text: shareText);

      // The temporary file will be cleaned up by the OS later
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.albumsExportError('$e')),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleImportAlbum() async {
    try {
      final shareService = const ShareService();
      final archiveService = ArchiveService(_controller.storageService);

      final file = await shareService.pickPhotopushArchive();
      if (file == null) return;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.albumsImporting),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      String? importedName;
      try {
        importedName = await archiveService.importArchive(file);
      } on StateError catch (_) {
        if (mounted) {
          final newName = await showDialog<String>(
            context: context,
            builder: (ctx) {
              final textController = TextEditingController();
              final l10n = ctx.l10n;
              return AlertDialog(
                title: Text(l10n.albumsImportConflictTitle),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.albumsImportConflictBody),
                    const SizedBox(height: 16),
                    TextField(
                      controller: textController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(null),
                    child: Text(l10n.commonCancel),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(ctx).pop(textController.text.trim()),
                    child: Text(l10n.commonImport),
                  ),
                ],
              );
            },
          );

          if (newName != null && newName.isNotEmpty) {
            importedName = await archiveService.importArchive(
              file,
              targetAlbumName: newName,
            );
          }
        }
      }

      if (importedName != null && mounted) {
        await _controller.loadAlbums();
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.albumsImported(importedName)),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.albumsImportInvalid),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final albums = _controller.filteredAlbums;

        return Scaffold(
          appBar: AppBar(
            title: _isSearchOpen
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: l10n.albumsSearchHint,
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    onChanged: (val) => _controller.setSearchQuery(val),
                  )
                : Row(
                    children: [
                      Text(
                        l10n.appTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
            actions: [
              if (_isSearchOpen)
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.albumsCloseSearch,
                  onPressed: () {
                    setState(() {
                      _isSearchOpen = false;
                      _searchController.clear();
                      _controller.clearSearch();
                    });
                  },
                )
              else ...[
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.albumsNewAlbum,
                  onPressed: _handleCreateAlbum,
                ),
                if (_controller.allAlbums.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: l10n.albumsSearch,
                    onPressed: () {
                      setState(() => _isSearchOpen = true);
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.file_download_outlined),
                  tooltip: l10n.albumsImport,
                  onPressed: _handleImportAlbum,
                ),
                IconButton(
                  icon: const Icon(Icons.storage_outlined),
                  tooltip: l10n.albumsFileManager,
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (context) => FileManagerScreen(
                              storageService: _controller.storageService,
                            ),
                          ),
                        )
                        .then((_) {
                          if (mounted) _controller.loadAlbums();
                        });
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: l10n.albumsSettings,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => SettingsScreen(
                          controller: widget.settingsController,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => _controller.loadAlbums(),
            child: _buildBody(albums),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _handleCreateAlbum,
            icon: const Icon(Icons.add),
            label: Text(l10n.albumsNewAlbum),
          ),
        );
      },
    );
  }

  Widget _buildBody(List<AlbumLoadResult> albums) {
    if (_controller.isLoading && _controller.allAlbums.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.errorMessage != null && _controller.allAlbums.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.albumsLoadError(_controller.errorMessage!),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _controller.loadAlbums(),
                child: Text(context.l10n.commonRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller.allAlbums.isEmpty) {
      return EmptyAlbumsView(onCreateAlbum: _handleCreateAlbum);
    }

    if (albums.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              context.l10n.albumsNoSearchResults(_searchController.text),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth < 600
            ? 1
            : constraints.maxWidth < 950
            ? 2
            : 3;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: crossAxisCount == 1 ? 1.7 : 1.25,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            final result = albums[index];
            return AlbumCard(
              key: ValueKey(result.albumName),
              result: result,
              controller: _controller,
              onTap: () async {
                if (result is AlbumLoadSuccess) {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => AlbumDetailScreen(
                        album: result.album,
                        settingsController: widget.settingsController,
                      ),
                    ),
                  );
                  if (mounted) {
                    await _controller.loadAlbums();
                  }
                }
              },
              onRename: () => _handleRenameAlbum(result.albumName),
              onDuplicate: () => _handleDuplicateAlbum(result.albumName),
              onExport: () => _handleExportAlbum(result.albumName),
              onDelete: () => _handleDeleteAlbum(result.albumName),
            );
          },
        );
      },
    );
  }
}
