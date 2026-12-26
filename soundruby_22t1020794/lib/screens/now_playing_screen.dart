import 'package:flutter/material.dart';

import '../controllers/audio_player_controller.dart';
import '../controllers/library_store.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/utils/duration_formatter.dart';
import '../core/utils/lrc_parser.dart';
import '../core/widgets/empty_state_view.dart';
import '../core/widgets/motion_widgets.dart';
import '../models/lyric_line.dart';
import '../models/song.dart';
import '../widgets/audio_info_sheet.dart';
import '../widgets/create_playlist_dialog.dart';
import '../widgets/lyrics_view.dart';
import '../widgets/song_artwork.dart';

/// Màn hình Phát nhạc (`Now Playing`):
/// - Trên màn hình rộng: chia 2 cột (trái là Bìa album + Bộ điều khiển, phải là Lời bài hát đồng bộ).
/// - Trên điện thoại: khi bật `Lyrics`, cụm điều khiển tự động thu gọn và hạ sát xuống dưới
///   để khung lời bài hát tự mở rộng chiếm toàn bộ phần không gian phía trên.
class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({
    super.key,
    required this.libraryStore,
    required this.audioController,
    required this.onOpenQueue,
    required this.onAddFiles,
  });

  final LibraryStore libraryStore;
  final AudioPlayerController audioController;
  final VoidCallback onOpenQueue;
  final VoidCallback onAddFiles;

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _showLyricsOnMobile = false;
  double? _draggingMs;

  @override
  Widget build(BuildContext context) {
    final song = widget.audioController.currentSong;
    if (song == null) {
      return EmptyStateView(
        icon: Icons.music_note_rounded,
        title: 'Chưa chọn bài hát nào',
        message:
            'Hãy chọn 1 bài trong Thư viện hoặc bấm Add files để phát nhạc Hi-Res FLAC.',
        actionLabel: 'Add files',
        onAction: widget.onAddFiles,
      );
    }

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        if (isWide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 20),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: SingleChildScrollView(
                    child: _buildStandardPlayerColumn(
                      context,
                      song,
                      showLyricsToggle: false,
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                Expanded(
                  flex: 5,
                  child: _buildWideLyricsCard(context),
                ),
              ],
            ),
          );
        }

        // Giao diện Mobile: chuyển mượt Crossfade + Scale in giữa Bìa album và khung Lyrics mở rộng
        final showExpandedLyrics =
            _showLyricsOnMobile && constraints.maxHeight >= 460;
        final reducedMotion = MediaQuery.disableAnimationsOf(context);

        return AnimatedSwitcher(
          duration: SoundRubyMotion.resolve(context, SoundRubyMotion.panel),
          switchInCurve: SoundRubyMotion.easeOut,
          switchOutCurve: SoundRubyMotion.easeOut,
          transitionBuilder: (child, animation) {
            final fade = FadeTransition(opacity: animation, child: child);
            if (reducedMotion) return fade;
            final scale = Tween<double>(begin: 0.97, end: 1.0).animate(animation);
            return ScaleTransition(scale: scale, child: fade);
          },
          child: showExpandedLyrics
              ? Center(
                  key: const ValueKey('mobile_lyrics_mode'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        children: [
                          Expanded(
                            child: RepaintBoundary(
                              child: Container(
                                key: const ValueKey('mobile_expanded_lyrics_box'),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surface
                                      .withValues(alpha: 0.58),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .outline
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                                child: _SyncedLyricsHost(
                                  lines: widget.audioController.currentLyrics,
                                  positionListenable:
                                      widget.audioController.positionListenable,
                                  onSeek: widget.audioController.seek,
                                  onImportLrc: widget.onAddFiles,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildCompactBottomControls(context, song),
                        ],
                      ),
                    ),
                  ),
                )
              : LayoutBuilder(
                  key: const ValueKey('mobile_artwork_mode'),
                  builder: (context, inner) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (inner.maxHeight - 26)
                              .clamp(0.0, double.infinity),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: _buildStandardPlayerColumn(
                              context,
                              song,
                              showLyricsToggle: true,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
      ),
    );
  }

  Widget _buildWideLyricsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.lyrics_rounded,
                  size: 19,
                  color: SoundRubyColors.rubyGlow,
                ),
                const SizedBox(width: 8),
                Text(
                  'Lời bài hát (Lyrics)',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: RepaintBoundary(
              child: _SyncedLyricsHost(
                lines: widget.audioController.currentLyrics,
                positionListenable: widget.audioController.positionListenable,
                onSeek: widget.audioController.seek,
                onImportLrc: widget.onAddFiles,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Cụm điều khiển gọn đặt sát dưới đáy khi mở rộng Lyrics trên Mobile.
  Widget _buildCompactBottomControls(BuildContext context, Song song) {
    final theme = Theme.of(context);
    final controller = widget.audioController;
    final isFavorite = widget.libraryStore.isFavorite(song.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Hàng tiêu đề gọn: tên bài + nghệ sĩ + badge Hi-Res inline + nút Tim
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildFormatPill(context, song, compact: true),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${song.artist} • ${song.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedFavoriteIconButton(
              isFavorite: isFavorite,
              iconSize: 22,
              visualDensity: VisualDensity.compact,
              onPressed: () => widget.libraryStore.toggleFavorite(song.id),
            ),
          ],
        ),
        if (controller.errorMessage != null) _buildErrorBanner(theme, controller),
        _buildSeekSection(theme, controller, compact: true),
        const SizedBox(height: 4),
        _buildTransportControls(theme, controller, playButtonSize: 54),
        const SizedBox(height: 10),
        _buildUtilityChipRow(context, song, showLyricsToggle: true),
      ],
    );
  }

  /// Cụm điều khiển đầy đủ (chế độ Bìa album trên Mobile & cột trái Desktop).
  Widget _buildStandardPlayerColumn(
    BuildContext context,
    Song song, {
    required bool showLyricsToggle,
  }) {
    final theme = Theme.of(context);
    final controller = widget.audioController;
    final isFavorite = widget.libraryStore.isFavorite(song.id);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showLyricsToggle && _showLyricsOnMobile)
          Container(
            height: 260,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.65),
              ),
            ),
            child: _SyncedLyricsHost(
              lines: controller.currentLyrics,
              positionListenable: controller.positionListenable,
              onSeek: controller.seek,
              onImportLrc: widget.onAddFiles,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: AnimatedScale(
              duration: SoundRubyMotion.resolve(
                context,
                const Duration(milliseconds: 260),
              ),
              curve: SoundRubyMotion.easeOut,
              scale: controller.isPlaying ? 1.0 : 0.94,
              child: AnimatedSwitcher(
                duration: SoundRubyMotion.resolve(
                  context,
                  SoundRubyMotion.standard,
                ),
                switchInCurve: SoundRubyMotion.easeOut,
                switchOutCurve: SoundRubyMotion.easeOut,
                transitionBuilder: (child, animation) {
                  final fade = FadeTransition(opacity: animation, child: child);
                  if (MediaQuery.disableAnimationsOf(context)) return fade;
                  final scale = Tween<double>(begin: 0.97, end: 1.0)
                      .animate(animation);
                  return ScaleTransition(scale: scale, child: fade);
                },
                child: SongArtwork(
                  key: ValueKey('artwork_${song.id}'),
                  coverBytes: song.coverBytes,
                  coverAssetPath: song.coverAssetPath,
                  size: MediaQuery.sizeOf(context).height < 850 ? 216 : 256,
                  borderRadius: 22,
                  isActive: controller.isPlaying,
                ),
              ),
            ),
          ),

        const SizedBox(height: 10),
        _buildFormatPill(context, song),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${song.artist} • ${song.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedFavoriteIconButton(
              isFavorite: isFavorite,
              iconSize: 26,
              onPressed: () => widget.libraryStore.toggleFavorite(song.id),
            ),
          ],
        ),

        if (controller.errorMessage != null) _buildErrorBanner(theme, controller),

        const SizedBox(height: 12),
        _buildSeekSection(theme, controller),
        const SizedBox(height: 10),
        _buildTransportControls(theme, controller, playButtonSize: 66),
        const SizedBox(height: 14),
        _buildUtilityChipRow(
          context,
          song,
          showLyricsToggle: showLyricsToggle,
        ),
      ],
    );
  }

  Widget _buildFormatPill(
    BuildContext context,
    Song song, {
    bool compact = false,
  }) {
    final accent = song.isHiRes
        ? SoundRubyColors.hiResGold
        : SoundRubyColors.rubyGlow;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => AudioInfoSheet.show(context, song),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: (song.isHiRes
                  ? SoundRubyColors.hiResGold
                  : SoundRubyColors.rubyPrimary)
              .withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              song.isHiRes
                  ? Icons.high_quality_rounded
                  : Icons.audiotrack_rounded,
              size: compact ? 13 : 15,
              color: accent,
            ),
            const SizedBox(width: 5),
            Text(
              compact ? song.formatLabel : song.technicalSpecsLabel,
              style: TextStyle(
                fontSize: compact ? 10.5 : 12,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(ThemeData theme, AudioPlayerController controller) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        controller.errorMessage!,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }

  Widget _buildSeekSection(
    ThemeData theme,
    AudioPlayerController controller, {
    bool compact = false,
  }) {
    final totalMs = controller.duration.inMilliseconds.toDouble();

    return ValueListenableBuilder<Duration>(
      valueListenable: controller.positionListenable,
      builder: (context, pos, _) {
        final currentMs =
            (_draggingMs ?? pos.inMilliseconds.toDouble())
                .clamp(0.0, totalMs > 0 ? totalMs : 1.0);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SliderTheme(
              data: theme.sliderTheme.copyWith(
                overlayShape: compact
                    ? const RoundSliderOverlayShape(overlayRadius: 14)
                    : null,
              ),
              child: SizedBox(
                height: compact ? 28 : 36,
                child: Slider(
                  value: currentMs,
                  min: 0,
                  max: totalMs > 0 ? totalMs : 1.0,
                  onChanged: totalMs > 0
                      ? (val) => setState(() => _draggingMs = val)
                      : null,
                  onChangeEnd: totalMs > 0
                      ? (val) {
                          setState(() => _draggingMs = null);
                          controller.seek(Duration(milliseconds: val.round()));
                        }
                      : null,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DurationFormatter.format(
                      Duration(milliseconds: currentMs.round()),
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.65),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    DurationFormatter.format(controller.duration),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.65),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTransportControls(
    ThemeData theme,
    AudioPlayerController controller, {
    required double playButtonSize,
  }) {
    final skipSize = playButtonSize >= 60 ? 34.0 : 28.0;
    final playIconSize = playButtonSize >= 60 ? 36.0 : 30.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: 'Phát ngẫu nhiên',
          icon: Icon(
            Icons.shuffle_rounded,
            color: controller.shuffleEnabled
                ? SoundRubyColors.rubyGlow
                : theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
          onPressed: controller.toggleShuffle,
        ),
        IconButton(
          tooltip: 'Bài trước',
          iconSize: skipSize,
          icon: const Icon(Icons.skip_previous_rounded),
          onPressed: controller.previousSong,
        ),
        PressableScale(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: playButtonSize,
            height: playButtonSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  SoundRubyColors.rubyGlow,
                  SoundRubyColors.rubyPrimary,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: SoundRubyColors.rubyPrimary.withValues(alpha: 0.45),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: IconButton(
              tooltip: controller.isPlaying ? 'Tạm dừng' : 'Phát nhạc',
              iconSize: playIconSize,
              color: Colors.white,
              icon: AnimatedSwitcher(
                duration: SoundRubyMotion.resolve(context, SoundRubyMotion.fast),
                switchInCurve: SoundRubyMotion.easeOut,
                switchOutCurve: SoundRubyMotion.easeOut,
                transitionBuilder: (child, animation) {
                  final fade = FadeTransition(opacity: animation, child: child);
                  if (MediaQuery.disableAnimationsOf(context)) return fade;
                  final scale = Tween<double>(begin: 0.85, end: 1.0)
                      .animate(animation);
                  return ScaleTransition(scale: scale, child: fade);
                },
                child: controller.isLoading
                    ? const SizedBox(
                        key: ValueKey('play_loading'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        controller.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        key: ValueKey(
                          controller.isPlaying ? 'icon_pause' : 'icon_play',
                        ),
                      ),
              ),
              onPressed: controller.togglePlayPause,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Bài kế tiếp',
          iconSize: skipSize,
          icon: const Icon(Icons.skip_next_rounded),
          onPressed: controller.nextSong,
        ),
        IconButton(
          tooltip: switch (controller.repeatMode) {
            PlaybackRepeatMode.off => 'Lặp lại: Tắt',
            PlaybackRepeatMode.all => 'Lặp lại: Toàn bộ hàng đợi',
            PlaybackRepeatMode.one => 'Lặp lại: 1 bài',
          },
          icon: Icon(
            controller.repeatMode == PlaybackRepeatMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: controller.repeatMode != PlaybackRepeatMode.off
                ? SoundRubyColors.rubyGlow
                : theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
          onPressed: controller.cycleRepeatMode,
        ),
      ],
    );
  }

  /// Hàng tiện ích gọn 1 dòng duy nhất (`Lyrics`, `Playlist`, `Queue`, `Audio Info`).
  Widget _buildUtilityChipRow(
    BuildContext context,
    Song song, {
    required bool showLyricsToggle,
  }) {
    final controller = widget.audioController;

    final chips = <Widget>[
      if (showLyricsToggle)
        FilterChip(
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          selected: _showLyricsOnMobile,
          avatar: const Icon(Icons.lyrics_rounded, size: 15),
          label: const Text('Lyrics', style: TextStyle(fontSize: 12)),
          onSelected: (v) => setState(() => _showLyricsOnMobile = v),
        ),
      ActionChip(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        avatar: const Icon(Icons.playlist_add_rounded, size: 16),
        label: const Text('Playlist', style: TextStyle(fontSize: 12)),
        onPressed: () => AddToPlaylistSheet.show(
          context,
          store: widget.libraryStore,
          song: song,
        ),
      ),
      ActionChip(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        avatar: const Icon(Icons.queue_music_rounded, size: 16),
        label: Text(
          'Queue (${controller.queue.length})',
          style: const TextStyle(fontSize: 12),
        ),
        onPressed: widget.onOpenQueue,
      ),
      ActionChip(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        avatar: const Icon(Icons.info_outline_rounded, size: 16),
        label: const Text('Audio Info', style: TextStyle(fontSize: 12)),
        onPressed: () => AudioInfoSheet.show(context, song),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < chips.length; i++) ...[
            chips[i],
            if (i < chips.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

/// Bọc `LyricsView` để chỉ rebuild khi câu lời đang hát (`activeIndex`) thực sự đổi,
/// thay vì rebuild toàn bộ 50+ dòng lời mỗi 250 ms.
class _SyncedLyricsHost extends StatefulWidget {
  const _SyncedLyricsHost({
    required this.lines,
    required this.positionListenable,
    required this.onSeek,
    required this.onImportLrc,
  });

  final List<LyricLine> lines;
  final ValueNotifier<Duration> positionListenable;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onImportLrc;

  @override
  State<_SyncedLyricsHost> createState() => _SyncedLyricsHostState();
}

class _SyncedLyricsHostState extends State<_SyncedLyricsHost> {
  late int _activeIndex;
  late Duration _effectivePosition;

  @override
  void initState() {
    super.initState();
    _effectivePosition = widget.positionListenable.value;
    _activeIndex = LrcParser.findActiveIndex(widget.lines, _effectivePosition);
    widget.positionListenable.addListener(_onPositionChanged);
  }

  @override
  void didUpdateWidget(covariant _SyncedLyricsHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.positionListenable != widget.positionListenable) {
      oldWidget.positionListenable.removeListener(_onPositionChanged);
      widget.positionListenable.addListener(_onPositionChanged);
    }
    if (!identical(oldWidget.lines, widget.lines)) {
      _effectivePosition = widget.positionListenable.value;
      _activeIndex =
          LrcParser.findActiveIndex(widget.lines, _effectivePosition);
    }
  }

  void _onPositionChanged() {
    final pos = widget.positionListenable.value;
    final nextIndex = LrcParser.findActiveIndex(widget.lines, pos);
    if (nextIndex != _activeIndex) {
      setState(() {
        _activeIndex = nextIndex;
        _effectivePosition = pos;
      });
    }
  }

  @override
  void dispose() {
    widget.positionListenable.removeListener(_onPositionChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LyricsView(
      lines: widget.lines,
      position: _effectivePosition,
      onSeek: widget.onSeek,
      onImportLrc: widget.onImportLrc,
    );
  }
}
