import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../controllers/audio_player_controller.dart';
import '../controllers/library_store.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/utils/soundruby_snackbar.dart';
import '../core/widgets/empty_state_view.dart';
import '../core/widgets/motion_widgets.dart';
import '../models/album_group.dart';
import '../models/artist_group.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../widgets/album_artist_grid.dart';
import '../widgets/audio_info_sheet.dart';
import '../widgets/create_playlist_dialog.dart';
import '../widgets/library_toolbar.dart';
import '../widgets/storage_permission_banner.dart';
import '../widgets/track_row_tile.dart';
import 'collection_detail_screen.dart';

/// Màn hình Thư viện (Library) trung tâm với đủ 4 categories chuẩn BitSpring:
/// `Albums` | `Artists` | `Tracks` | `Playlists` + `Search` + `Shuffle` + `Hi-res only` + `Heart` + `Sort`.
/// Mở chi tiết Album / Artist / Playlist ngay trong cùng khung nền Ambient Glow, giữ nguyên Queue & MiniPlayerBar.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.libraryStore,
    required this.audioController,
    required this.onAddFiles,
  });

  final LibraryStore libraryStore;
  final AudioPlayerController audioController;
  final VoidCallback onAddFiles;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  LibraryCollectionTarget? _openedCollection;
  LibraryCategory? _lastCategory;
  bool _navigatingForward = true;

  LibraryStore get libraryStore => widget.libraryStore;
  AudioPlayerController get audioController => widget.audioController;
  VoidCallback get onAddFiles => widget.onAddFiles;

  void _openCollection(LibraryCollectionTarget target) {
    setState(() {
      _navigatingForward = true;
      _openedCollection = target;
    });
  }

  void _closeCollection() {
    setState(() {
      _navigatingForward = false;
      _openedCollection = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentCategory = libraryStore.selectedCategory;
    if (_lastCategory != null && _lastCategory != currentCategory) {
      _openedCollection = null;
      _navigatingForward = false;
    }
    _lastCategory = currentCategory;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        final tracks = libraryStore.filteredTracks;
        final opened = _openedCollection;
        final reducedMotion = MediaQuery.disableAnimationsOf(context);
        final activeKey = opened != null
            ? ValueKey('collection_${opened.playlistId ?? opened.title}')
            : const ValueKey('library_root');

        return Padding(
          padding: EdgeInsets.fromLTRB(isWide ? 18 : 12, 8, isWide ? 18 : 12, 0),
          // Chuyển cảnh có hướng (Direction-aware) khi đi vào / quay ra chi tiết Album, Artist, Playlist
          child: AnimatedSwitcher(
            duration: SoundRubyMotion.resolve(
              context,
              SoundRubyMotion.standard,
            ),
            switchInCurve: SoundRubyMotion.easeOut,
            switchOutCurve: SoundRubyMotion.easeOut,
            transitionBuilder: (child, animation) {
              final fade = FadeTransition(opacity: animation, child: child);
              if (reducedMotion) return fade;
              final isIncoming = child.key == activeKey;
              final dx = _navigatingForward
                  ? (isIncoming ? 0.04 : -0.04)
                  : (isIncoming ? -0.04 : 0.04);
              final slide = Tween<Offset>(
                begin: Offset(dx, 0),
                end: Offset.zero,
              ).animate(animation);
              return SlideTransition(position: slide, child: fade);
            },
            child: opened != null
                ? RepaintBoundary(
                    key: activeKey,
                    child: CollectionDetailView(
                      target: opened,
                      libraryStore: libraryStore,
                      audioController: audioController,
                      isWide: isWide,
                      onBack: _closeCollection,
                    ),
                  )
                : Column(
                    key: activeKey,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StoragePermissionBanner(
                        permissionState: libraryStore.permissionState,
                        isScanning: libraryStore.isScanning,
                        onRequestPermission: () =>
                            libraryStore.requestStoragePermissionAndScan(),
                        onOpenSettings: () =>
                            libraryStore.openDeviceAppSettings(),
                      ),
                      LibraryToolbar(
                        store: libraryStore,
                        trackCount: tracks.length,
                        onShufflePressed: () {
                          if (tracks.isEmpty) return;
                          audioController.playQueue(tracks, shuffle: true);
                        },
                      ),
                      const SizedBox(height: 12),
                      if (libraryStore.isScanning)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                      Expanded(
                        child: switch (libraryStore.selectedCategory) {
                          LibraryCategory.albums => _buildAlbumsTab(context),
                          LibraryCategory.artists => _buildArtistsTab(context),
                          LibraryCategory.tracks =>
                            _buildTracksTab(context, tracks, isWide),
                          LibraryCategory.playlists =>
                            _buildPlaylistsTab(context),
                        },
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildTracksTab(
    BuildContext context,
    List<Song> tracks,
    bool isWide,
  ) {
    if (tracks.isEmpty) {
      final hasFilters = libraryStore.searchQuery.isNotEmpty ||
          libraryStore.hiResOnly ||
          libraryStore.favoritesOnly;
      return EmptyStateView(
        icon: hasFilters ? Icons.search_off_rounded : Icons.library_music_rounded,
        title: hasFilters
            ? 'Không tìm thấy bài hát phù hợp'
            : 'Thư viện đang trống',
        message: hasFilters
            ? 'Thử xóa bộ lọc Hi-Res / Yêu thích hoặc nhập từ khóa tìm kiếm khác.'
            : 'Thêm file nhạc FLAC, MP3, WAV từ máy của bạn để nghe offline.',
        actionLabel: hasFilters ? 'Xóa bộ lọc' : 'Add files',
        onAction: hasFilters ? libraryStore.clearFilters : onAddFiles,
      );
    }

    return Column(
      children: [
        if (isWide) _TracksTableHeader(store: libraryStore),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 112),
            itemExtent: isWide ? 64 : 72,
            scrollCacheExtent: const ScrollCacheExtent.pixels(360),
            itemCount: tracks.length,
            itemBuilder: (context, index) {
              final song = tracks[index];
              final isCurrent = audioController.currentSong?.id == song.id;
              return TrackRowTile(
                song: song,
                trackNumber: index + 1,
                isWide: isWide,
                isCurrent: isCurrent,
                isPlaying: audioController.isPlaying && isCurrent,
                isFavorite: libraryStore.isFavorite(song.id),
                onTap: () => audioController.playQueue(
                  tracks,
                  startIndex: index,
                ),
                onToggleFavorite: () => libraryStore.toggleFavorite(song.id),
                onAction: (action) => _handleTrackAction(context, song, action),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAlbumsTab(BuildContext context) {
    final albums = libraryStore.albums;
    if (albums.isEmpty) {
      return EmptyStateView(
        icon: Icons.album_outlined,
        title: 'Chưa có Album phù hợp',
        message:
            'Các bài hát FLAC/MP3 có thẻ Album sẽ tự động được gom nhóm tại đây.',
        actionLabel: libraryStore.searchQuery.isNotEmpty ||
                libraryStore.hiResOnly ||
                libraryStore.favoritesOnly
            ? 'Xóa bộ lọc'
            : 'Add files',
        onAction: libraryStore.searchQuery.isNotEmpty ||
                libraryStore.hiResOnly ||
                libraryStore.favoritesOnly
            ? libraryStore.clearFilters
            : onAddFiles,
      );
    }

    return AlbumGridView(
      albums: albums,
      onAlbumTap: (AlbumGroup album) {
        _openCollection(
          LibraryCollectionTarget(
            title: album.name,
            subtitle: album.artist,
            backLabel: 'Albums',
            coverAssetPath: album.coverAssetPath,
            coverBytes: album.coverBytes,
            songsResolver: (store) => store.allSongs
                .where((s) => s.album == album.name)
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildArtistsTab(BuildContext context) {
    final artists = libraryStore.artists;
    if (artists.isEmpty) {
      return EmptyStateView(
        icon: Icons.person_search_outlined,
        title: 'Chưa có Nghệ sĩ phù hợp',
        message:
            'SoundRUBY sẽ tự gom các bài hát theo tên Nghệ sĩ khi bạn nhập nhạc vào.',
        actionLabel: 'Add files',
        onAction: onAddFiles,
      );
    }

    return ArtistGridView(
      artists: artists,
      onArtistTap: (ArtistGroup artist) {
        _openCollection(
          LibraryCollectionTarget(
            title: artist.name,
            subtitle: '${artist.albumCount} album',
            backLabel: 'Artists',
            coverAssetPath: artist.coverAssetPath,
            coverBytes: artist.coverBytes,
            icon: Icons.person_rounded,
            songsResolver: (store) => store.allSongs
                .where((s) => s.artist == artist.name)
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildPlaylistsTab(BuildContext context) {
    final playlists = libraryStore.filteredPlaylists;
    final favCount = libraryStore.favoriteSongs.length;
    final recentCount = libraryStore.recentSongs.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 148),
      children: [
        // Hàng nút tạo Playlist mới
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Bộ sưu tập cá nhân',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _createNewPlaylist(context),
                icon: const Icon(Icons.playlist_add_rounded, size: 18),
                label: const Text('Tạo Playlist'),
              ),
            ],
          ),
        ),

        // Thẻ Bài hát yêu thích (cố định)
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  colors: [
                    SoundRubyColors.rubyPrimary,
                    SoundRubyColors.rubySoft,
                  ],
                ),
              ),
              child: const Icon(Icons.favorite_rounded, color: Colors.white),
            ),
            title: const Text(
              'Bài hát yêu thích',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('$favCount bài hát đã thả tim'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _openCollection(
                LibraryCollectionTarget(
                  title: 'Bài hát yêu thích',
                  subtitle: 'Danh sách yêu thích của bạn',
                  backLabel: 'Playlists',
                  icon: Icons.favorite_rounded,
                  songsResolver: (store) => store.favoriteSongs,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Thẻ Nghe gần đây
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: SoundRubyColors.hiResGold.withValues(alpha: 0.16),
              ),
              child: const Icon(
                Icons.history_rounded,
                color: SoundRubyColors.hiResGold,
              ),
            ),
            title: const Text(
              'Nghe gần đây',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('$recentCount bài hát vừa phát'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _openCollection(
                LibraryCollectionTarget(
                  title: 'Nghe gần đây',
                  subtitle: 'Lịch sử phát gần nhất',
                  backLabel: 'Playlists',
                  icon: Icons.history_rounded,
                  songsResolver: (store) => store.recentSongs,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        if (playlists.isEmpty)
          EmptyStateView(
            icon: Icons.queue_music_rounded,
            title: 'Chưa có Playlist tự tạo',
            message:
                'Tạo Playlist riêng để gom các bản FLAC Hi-Res theo tâm trạng (dữ liệu được lưu tự động trên máy).',
            actionLabel: 'Tạo Playlist đầu tiên',
            onAction: () => _createNewPlaylist(context),
          )
        else
          ...playlists.map((playlist) => _buildPlaylistTile(context, playlist)),
      ],
    );
  }

  Widget _buildPlaylistTile(BuildContext context, Playlist playlist) {
    final resolvedCount = libraryStore.songsForPlaylist(playlist).length;
    return Dismissible(
      key: ValueKey('playlist_${playlist.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
      onDismissed: (_) => _deletePlaylistWithUndo(context, playlist),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: CircleAvatar(
            radius: 24,
            backgroundColor:
                SoundRubyColors.rubyPrimary.withValues(alpha: 0.16),
            child: const Icon(
              Icons.queue_music_rounded,
              color: SoundRubyColors.rubyGlow,
            ),
          ),
          title: Text(
            playlist.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text('$resolvedCount bài hát • Vuốt trái để xóa'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Xóa Playlist',
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                onPressed: () => _deletePlaylistWithUndo(context, playlist),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          onTap: () {
            _openCollection(
              LibraryCollectionTarget(
                title: playlist.name,
                subtitle: 'Playlist cá nhân',
                backLabel: 'Playlists',
                playlistId: playlist.id,
                icon: Icons.queue_music_rounded,
                songsResolver: (store) {
                  final latest = store.playlists
                      .where((p) => p.id == playlist.id)
                      .firstOrNull;
                  return latest == null
                      ? const []
                      : store.songsForPlaylist(latest);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _createNewPlaylist(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final name = await CreatePlaylistDialog.show(context, store: libraryStore);
    if (name == null) return;
    await libraryStore.createPlaylist(name);
    showSoundRubySnackBar(
      messenger,
      message: 'Đã tạo Playlist "$name"',
    );
  }

  Future<void> _deletePlaylistWithUndo(
    BuildContext context,
    Playlist playlist,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await libraryStore.deletePlaylist(playlist.id);
    if (deleted == null) return;
    final (removed, idx) = deleted;
    showSoundRubySnackBar(
      messenger,
      message: 'Đã xóa Playlist "${removed.name}"',
      actionLabel: 'Hoàn tác',
      onAction: () => libraryStore.restorePlaylist(removed, idx),
    );
  }

  Future<void> _handleTrackAction(
    BuildContext context,
    Song song,
    TrackRowAction action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case TrackRowAction.playNext:
        audioController.playNext(song);
        showSoundRubySnackBar(
          messenger,
          message: 'Sẽ phát "${song.title}" tiếp theo',
        );
      case TrackRowAction.addToQueue:
        audioController.addToQueue(song);
        showSoundRubySnackBar(
          messenger,
          message: 'Đã thêm "${song.title}" vào hàng đợi',
        );
      case TrackRowAction.addToPlaylist:
        await AddToPlaylistSheet.show(
          context,
          store: libraryStore,
          song: song,
        );
      case TrackRowAction.audioInfo:
        await AudioInfoSheet.show(context, song);
      case TrackRowAction.removeFromPlaylist:
        break;
    }
  }
}

/// Hàng tiêu đề cột giống BitSpring cho màn hình rộng (bấm để sắp xếp `Title ^`, `Artist`, `Album`, `Format`, `Time`).
class _TracksTableHeader extends StatelessWidget {
  const _TracksTableHeader({required this.store});

  final LibraryStore store;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  '#',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
                ),
              ),
              const SizedBox(width: 62),
              Expanded(
                flex: 3,
                child: _SortableColumnHeader(
                  label: 'Title',
                  field: TrackSortField.title,
                  store: store,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _SortableColumnHeader(
                  label: 'Artist',
                  field: TrackSortField.artist,
                  store: store,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _SortableColumnHeader(
                  label: 'Album',
                  field: TrackSortField.album,
                  store: store,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 108,
                child: _SortableColumnHeader(
                  label: 'Format',
                  field: TrackSortField.quality,
                  store: store,
                ),
              ),
              SizedBox(
                width: 52,
                child: _SortableColumnHeader(
                  label: 'Time',
                  field: TrackSortField.duration,
                  store: store,
                  alignRight: true,
                ),
              ),
              const SizedBox(width: 86),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _SortableColumnHeader extends StatelessWidget {
  const _SortableColumnHeader({
    required this.label,
    required this.field,
    required this.store,
    this.alignRight = false,
  });

  final String label;
  final TrackSortField field;
  final LibraryStore store;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    final active = store.sortField == field;
    final color = active
        ? SoundRubyColors.rubyGlow
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);

    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => store.setSortField(field),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment:
              alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (active) ...[
              const SizedBox(width: 3),
              Icon(
                store.sortAscending
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: color,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
