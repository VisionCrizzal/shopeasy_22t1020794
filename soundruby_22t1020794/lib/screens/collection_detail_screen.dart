import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../controllers/audio_player_controller.dart';
import '../controllers/library_store.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/utils/soundruby_snackbar.dart';
import '../core/widgets/empty_state_view.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../widgets/audio_info_sheet.dart';
import '../widgets/create_playlist_dialog.dart';
import '../widgets/song_artwork.dart';
import '../widgets/track_row_tile.dart';

/// Mô tả bộ sưu tập đang mở xem chi tiết ngay bên trong `LibraryScreen`
/// (giữ nguyên nền Ambient Glow, thanh `Queue` bên trái và `MiniPlayerBar` đồng bộ với Library).
class LibraryCollectionTarget {
  const LibraryCollectionTarget({
    required this.title,
    required this.subtitle,
    required this.backLabel,
    required this.songsResolver,
    this.coverAssetPath,
    this.coverBytes,
    this.playlistId,
    this.icon = Icons.album_rounded,
  });

  final String title;
  final String subtitle;
  final String backLabel;
  final List<Song> Function(LibraryStore store) songsResolver;
  final String? coverAssetPath;
  final Uint8List? coverBytes;
  final String? playlistId;
  final IconData icon;
}

/// Giao diện chi tiết dùng chung cho **Album**, **Artist**, **Bài hát yêu thích**, **Nghe gần đây** và **Playlist**,
/// hiển thị đồng bộ trực tiếp trong khung `AppShell` (có nền Ambient Glow, cột `Queue` và `MiniPlayerBar`).
class CollectionDetailView extends StatelessWidget {
  const CollectionDetailView({
    super.key,
    required this.target,
    required this.libraryStore,
    required this.audioController,
    required this.isWide,
    required this.onBack,
  });

  final LibraryCollectionTarget target;
  final LibraryStore libraryStore;
  final AudioPlayerController audioController;
  final bool isWide;
  final VoidCallback onBack;

  Playlist? _resolvePlaylist(LibraryStore store) {
    final id = target.playlistId;
    if (id == null) return null;
    for (final p in store.playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final playlist = _resolvePlaylist(libraryStore);
    final displayTitle = playlist?.name ?? target.title;
    final songs = target.songsResolver(libraryStore);

    final pillBg = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.045);
    final pillBorder = theme.colorScheme.outline.withValues(alpha: 0.7);

    final resolvedCoverBytes = target.coverBytes ??
        songs.where((s) => s.coverBytes != null).firstOrNull?.coverBytes;
    final resolvedCoverAsset = target.coverAssetPath ??
        songs.where((s) => s.coverAssetPath != null).firstOrNull?.coverAssetPath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hàng điều hướng trên cùng đồng bộ kiểu glass pill với LibraryToolbar
        Row(
          children: [
            Material(
              color: pillBg,
              shape: StadiumBorder(side: BorderSide(color: pillBorder)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onBack,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back_rounded, size: 17),
                      const SizedBox(width: 6),
                      Text(
                        target.backLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
            if (playlist != null)
              Material(
                color: pillBg,
                shape: StadiumBorder(side: BorderSide(color: pillBorder)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () async {
                    final nextName = await CreatePlaylistDialog.show(
                      context,
                      store: libraryStore,
                      editingPlaylist: playlist,
                    );
                    if (nextName != null) {
                      await libraryStore.renamePlaylist(playlist.id, nextName);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_rounded, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Đổi tên',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Thẻ tiêu đề bộ sưu tập trong suốt nhẹ hoà cùng nền Ambient Glow
        Container(
          padding: EdgeInsets.all(isWide ? 16 : 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(
              alpha: isDark ? 0.34 : 0.56,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.65),
            ),
          ),
          child: Row(
            children: [
              _buildCoverVisual(
                context: context,
                size: isWide ? 84 : 72,
                coverBytes: resolvedCoverBytes,
                coverAssetPath: resolvedCoverAsset,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (isWide
                              ? theme.textTheme.headlineSmall
                              : theme.textTheme.titleLarge)
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${target.subtitle} • ${songs.length} bài hát',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          onPressed: songs.isEmpty
                              ? null
                              : () => audioController.playQueue(songs),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Phát tất cả'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          onPressed: songs.isEmpty
                              ? null
                              : () => audioController.playQueue(
                                    songs,
                                    shuffle: true,
                                  ),
                          icon: const Icon(Icons.shuffle_rounded, size: 17),
                          label: const Text('Trộn bài'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Thanh tiêu đề cột bảng giống tab Tracks khi ở màn hình rộng
        if (isWide && songs.isNotEmpty) const _CollectionTableHeader(),

        // Danh sách bài hát (có chừa đáy cho MiniPlayerBar nổi)
        Expanded(
          child: songs.isEmpty
              ? EmptyStateView(
                  icon: target.icon,
                  title: 'Chưa có bài hát nào',
                  message: playlist != null
                      ? 'Bấm menu 3 chấm ở bất kỳ bài hát nào trong Thư viện để thêm vào Playlist này.'
                      : 'Chưa có bài hát phù hợp trong danh sách này.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 112),
                  itemExtent: isWide ? 64 : 72,
                  scrollCacheExtent: const ScrollCacheExtent.pixels(360),
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    final isCurrent =
                        audioController.currentSong?.id == song.id;
                    return TrackRowTile(
                      song: song,
                      trackNumber: index + 1,
                      isWide: isWide,
                      isCurrent: isCurrent,
                      isPlaying: audioController.isPlaying && isCurrent,
                      isFavorite: libraryStore.isFavorite(song.id),
                      showRemoveFromPlaylist: playlist != null,
                      onTap: () => audioController.playQueue(
                        songs,
                        startIndex: index,
                      ),
                      onToggleFavorite: () =>
                          libraryStore.toggleFavorite(song.id),
                      onAction: (action) => _handleTrackAction(
                        context,
                        song,
                        action,
                        playlist,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCoverVisual({
    required BuildContext context,
    required double size,
    required Uint8List? coverBytes,
    required String? coverAssetPath,
  }) {
    if (coverBytes != null || coverAssetPath != null) {
      return SongArtwork(
        coverBytes: coverBytes,
        coverAssetPath: coverAssetPath,
        size: size,
        borderRadius: 14,
      );
    }

    final isHistory = target.icon == Icons.history_rounded;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: isHistory
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  SoundRubyColors.rubyPrimary,
                  SoundRubyColors.rubySoft,
                ],
              ),
        color: isHistory
            ? SoundRubyColors.hiResGold.withValues(alpha: 0.18)
            : null,
      ),
      child: Icon(
        target.icon,
        size: size * 0.42,
        color: isHistory ? SoundRubyColors.hiResGold : Colors.white,
      ),
    );
  }

  Future<void> _handleTrackAction(
    BuildContext context,
    Song song,
    TrackRowAction action,
    Playlist? playlist,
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
        if (playlist != null) {
          await libraryStore.removeSongFromPlaylist(playlist.id, song.id);
          showSoundRubySnackBar(
            messenger,
            message: 'Đã gỡ "${song.title}" khỏi ${playlist.name}',
            actionLabel: 'Hoàn tác',
            onAction: () =>
                libraryStore.addSongToPlaylist(playlist.id, song.id),
          );
        }
    }
  }
}

class _CollectionTableHeader extends StatelessWidget {
  const _CollectionTableHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      fontWeight: FontWeight.w500,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text('#', textAlign: TextAlign.center, style: style),
              ),
              const SizedBox(width: 62),
              Expanded(flex: 3, child: Text('Title', style: style)),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: Text('Artist', style: style)),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: Text('Album', style: style)),
              const SizedBox(width: 10),
              SizedBox(width: 108, child: Text('Format', style: style)),
              SizedBox(
                width: 52,
                child: Text('Time', textAlign: TextAlign.right, style: style),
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
