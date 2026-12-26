import 'package:flutter/material.dart';

import '../controllers/audio_player_controller.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/widgets/motion_widgets.dart';
import 'song_artwork.dart';

/// Thanh phát nhạc thu gọn dạng pill nổi kiểu BitSpring (không có thanh Volume).
class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({
    super.key,
    required this.controller,
    required this.onTapOpenNowPlaying,
    required this.onOpenQueue,
  });

  final AudioPlayerController controller;
  final VoidCallback onTapOpenNowPlaying;
  final VoidCallback onOpenQueue;

  @override
  Widget build(BuildContext context) {
    final song = controller.currentSong;
    if (song == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final totalMs = controller.duration.inMilliseconds;
    final isCompact = MediaQuery.sizeOf(context).width < 520;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Material(
        color: isDark
            ? Color.lerp(
                SoundRubyColors.darkSurfaceElevated,
                controller.ambientColor,
                0.22,
              )
            : theme.colorScheme.surface,
        elevation: isDark ? 6 : 3,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTapOpenNowPlaying,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: SoundRubyColors.rubyGlow.withValues(
                  alpha: isDark ? 0.35 : 0.25,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: SoundRubyMotion.resolve(
                          context,
                          const Duration(milliseconds: 200),
                        ),
                        switchInCurve: SoundRubyMotion.easeOut,
                        switchOutCurve: SoundRubyMotion.easeOut,
                        transitionBuilder: (child, animation) {
                          final fade =
                              FadeTransition(opacity: animation, child: child);
                          if (MediaQuery.disableAnimationsOf(context)) {
                            return fade;
                          }
                          final scale = Tween<double>(begin: 0.96, end: 1.0)
                              .animate(animation);
                          return ScaleTransition(scale: scale, child: fade);
                        },
                        child: SongArtwork(
                          key: ValueKey('mini_art_${song.id}'),
                          coverBytes: song.coverBytes,
                          coverAssetPath: song.coverAssetPath,
                          size: 46,
                          borderRadius: 10,
                          isActive: controller.isPlaying,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    song.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.68),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: song.isHiRes
                                        ? SoundRubyColors.hiResGold
                                        : SoundRubyColors.rubyGlow,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    song.formatLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: song.isHiRes
                                          ? SoundRubyColors.hiResGold
                                          : SoundRubyColors.rubyGlow,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (!isCompact)
                        IconButton(
                          tooltip: 'Bài trước',
                          icon: const Icon(Icons.skip_previous_rounded),
                          onPressed: controller.previousSong,
                        ),
                      PressableScale(
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: SoundRubyColors.rubyPrimary,
                            boxShadow: [
                              BoxShadow(
                                color: SoundRubyColors.rubyPrimary
                                    .withValues(alpha: 0.4),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: IconButton(
                            tooltip: controller.isPlaying ? 'Tạm dừng' : 'Phát',
                            color: Colors.white,
                            icon: AnimatedSwitcher(
                              duration: SoundRubyMotion.resolve(
                                context,
                                SoundRubyMotion.fast,
                              ),
                              switchInCurve: SoundRubyMotion.easeOut,
                              switchOutCurve: SoundRubyMotion.easeOut,
                              transitionBuilder: (child, animation) {
                                final fade = FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                                if (MediaQuery.disableAnimationsOf(context)) {
                                  return fade;
                                }
                                final scale =
                                    Tween<double>(begin: 0.85, end: 1.0)
                                        .animate(animation);
                                return ScaleTransition(
                                  scale: scale,
                                  child: fade,
                                );
                              },
                              child: controller.isLoading
                                  ? const SizedBox(
                                      key: ValueKey('mini_loading'),
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      controller.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      key: ValueKey(
                                        controller.isPlaying
                                            ? 'mini_pause'
                                            : 'mini_play',
                                      ),
                                    ),
                            ),
                            onPressed: controller.togglePlayPause,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bài kế tiếp',
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: controller.nextSong,
                      ),
                      if (!isCompact)
                        IconButton(
                          tooltip: 'Hàng đợi phát',
                          icon: const Icon(Icons.queue_music_rounded),
                          onPressed: onOpenQueue,
                        ),
                    ],
                  ),
                ),
                RepaintBoundary(
                  child: ValueListenableBuilder<Duration>(
                    valueListenable: controller.positionListenable,
                    builder: (context, pos, _) {
                      final progress = totalMs > 0
                          ? (pos.inMilliseconds / totalMs).clamp(0.0, 1.0)
                          : 0.0;
                      return LinearProgressIndicator(
                        value: progress,
                        minHeight: 2.5,
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          SoundRubyColors.rubyGlow,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
