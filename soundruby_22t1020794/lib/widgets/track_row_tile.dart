import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';
import '../core/utils/duration_formatter.dart';
import '../models/song.dart';
import 'song_artwork.dart';

enum TrackRowAction {
  playNext,
  addToQueue,
  addToPlaylist,
  audioInfo,
  removeFromPlaylist,
}

/// Dòng bài hát chuẩn BitSpring:
/// - Màn hình rộng (`isWide == true`): hiển thị dạng bảng gồm ảnh bìa, Title, Artist, Album, Format (`FLAC 24/96`), Time, Tim và menu `...`.
/// - Màn hình nhỏ (`isWide == false`): hiển thị gọn 2 dòng thân thiện cảm ứng, không tràn ngang.
class TrackRowTile extends StatelessWidget {
  const TrackRowTile({
    super.key,
    required this.song,
    required this.isWide,
    required this.isCurrent,
    required this.isPlaying,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onAction,
    this.trackNumber,
    this.showRemoveFromPlaylist = false,
  });

  final Song song;
  final bool isWide;
  final bool isCurrent;
  final bool isPlaying;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final ValueChanged<TrackRowAction> onAction;
  final int? trackNumber;
  final bool showRemoveFromPlaylist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeBg = isCurrent
        ? SoundRubyColors.rubyPrimary.withValues(alpha: isDark ? 0.16 : 0.10)
        : Colors.transparent;
    final titleColor = isCurrent
        ? (isDark ? SoundRubyColors.rubyGlow : SoundRubyColors.rubyPrimary)
        : theme.colorScheme.onSurface;
    final secondaryColor = theme.colorScheme.onSurface.withValues(alpha: 0.68);

    return Material(
      color: activeBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 12 : 10,
            vertical: isWide ? 8 : 10,
          ),
          child: isWide
              ? _buildWideRow(context, theme, titleColor, secondaryColor)
              : _buildMobileRow(context, theme, titleColor, secondaryColor),
        ),
      ),
    );
  }

  Widget _buildWideRow(
    BuildContext context,
    ThemeData theme,
    Color titleColor,
    Color secondaryColor,
  ) {
    return Row(
      children: [
        if (trackNumber != null) ...[
          SizedBox(
            width: 30,
            child: Text(
              '$trackNumber',
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isCurrent ? titleColor : secondaryColor,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        SongArtwork(
          coverBytes: song.coverBytes,
          coverAssetPath: song.coverAssetPath,
          size: 40,
          borderRadius: 8,
          isActive: isCurrent,
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Row(
            children: [
              if (isCurrent) ...[
                Icon(
                  isPlaying
                      ? Icons.graphic_eq_rounded
                      : Icons.pause_circle_outline_rounded,
                  size: 16,
                  color: titleColor,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            song.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: secondaryColor),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            song.album,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: secondaryColor),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 108,
          child: _FormatBadge(song: song),
        ),
        SizedBox(
          width: 52,
          child: Text(
            DurationFormatter.format(song.duration),
            textAlign: TextAlign.right,
            style: theme.textTheme.bodySmall?.copyWith(
              color: secondaryColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 6),
        _buildFavoriteButton(),
        _buildPopupMenu(),
      ],
    );
  }

  Widget _buildMobileRow(
    BuildContext context,
    ThemeData theme,
    Color titleColor,
    Color secondaryColor,
  ) {
    return Row(
      children: [
        SongArtwork(
          coverBytes: song.coverBytes,
          coverAssetPath: song.coverAssetPath,
          size: 48,
          borderRadius: 10,
          isActive: isCurrent,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (isCurrent) ...[
                    Icon(
                      isPlaying
                          ? Icons.graphic_eq_rounded
                          : Icons.pause_circle_outline_rounded,
                      size: 15,
                      color: titleColor,
                    ),
                    const SizedBox(width: 5),
                  ],
                  Expanded(
                    child: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      song.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _FormatBadge(song: song, compact: true),
                  const SizedBox(width: 6),
                  Text(
                    DurationFormatter.format(song.duration),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: secondaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _buildFavoriteButton(),
        _buildPopupMenu(),
      ],
    );
  }

  Widget _buildFavoriteButton() {
    return IconButton(
      tooltip: isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: 19,
        color: isFavorite ? SoundRubyColors.rubyGlow : null,
      ),
      onPressed: onToggleFavorite,
    );
  }

  Widget _buildPopupMenu() {
    return PopupMenuButton<TrackRowAction>(
      tooltip: 'Tùy chọn bài hát',
      icon: const Icon(Icons.more_vert_rounded, size: 19),
      onSelected: onAction,
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: TrackRowAction.playNext,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.queue_play_next_rounded, size: 20),
            title: Text('Phát tiếp theo'),
          ),
        ),
        const PopupMenuItem(
          value: TrackRowAction.addToQueue,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.add_to_queue_rounded, size: 20),
            title: Text('Thêm vào hàng đợi'),
          ),
        ),
        const PopupMenuItem(
          value: TrackRowAction.addToPlaylist,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.playlist_add_rounded, size: 20),
            title: Text('Thêm vào Playlist'),
          ),
        ),
        const PopupMenuItem(
          value: TrackRowAction.audioInfo,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline_rounded, size: 20),
            title: Text('Thông số âm thanh'),
          ),
        ),
        if (showRemoveFromPlaylist)
          const PopupMenuItem(
            value: TrackRowAction.removeFromPlaylist,
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.remove_circle_outline_rounded, size: 20),
              title: Text('Gỡ khỏi Playlist'),
            ),
          ),
      ],
    );
  }
}

class _FormatBadge extends StatelessWidget {
  const _FormatBadge({
    required this.song,
    this.compact = false,
  });

  final Song song;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isHiRes = song.isHiRes;
    final accent = isHiRes
        ? SoundRubyColors.hiResGold
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 2 : 3,
        ),
        decoration: BoxDecoration(
          color: isHiRes
              ? SoundRubyColors.hiResGold.withValues(alpha: 0.14)
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: isHiRes
              ? Border.all(
                  color: SoundRubyColors.hiResGold.withValues(alpha: 0.45),
                )
              : null,
        ),
        child: Text(
          song.formatLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: compact ? 10 : 11,
            fontWeight: isHiRes ? FontWeight.w700 : FontWeight.w500,
            color: accent,
          ),
        ),
      ),
    );
  }
}
