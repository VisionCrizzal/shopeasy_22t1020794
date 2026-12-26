import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../controllers/audio_player_controller.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/utils/duration_formatter.dart';

/// Bảng hàng đợi (`Queue`) giống cột trái BitSpring:
/// hiển thị danh sách phát, hỗ trợ kéo thả đổi thứ tự (`ReorderableListView`),
/// nút `Clear`, và nút `Add files` để nhập nhạc FLAC/MP3 từ máy.
class QueuePanel extends StatelessWidget {
  const QueuePanel({
    super.key,
    required this.controller,
    required this.onAddFiles,
    this.isImporting = false,
    this.isSheet = false,
  });

  final AudioPlayerController controller;
  final VoidCallback onAddFiles;
  final bool isImporting;
  final bool isSheet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final queue = controller.queue;

    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
          child: Row(
            children: [
              Text(
                'Queue',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Thêm file nhạc',
                icon: const Icon(Icons.add_rounded, size: 20),
                onPressed: isImporting ? null : onAddFiles,
              ),
              TextButton(
                onPressed: queue.isEmpty ? null : controller.clearQueue,
                child: const Text('Clear'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: queue.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Hàng đợi đang trống.\nChọn bài hát hoặc bấm Add files để bắt đầu nghe.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.65),
                        height: 1.45,
                      ),
                    ),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  scrollCacheExtent: const ScrollCacheExtent.pixels(320),
                  buildDefaultDragHandles: false,
                  itemCount: queue.length,
                  onReorderItem: controller.reorderQueue,
                  itemBuilder: (context, index) {
                    final song = queue[index];
                    final active = index == controller.currentIndex;
                    final activeColor = isDark
                        ? SoundRubyColors.rubyGlow
                        : SoundRubyColors.rubyPrimary;
                    return Padding(
                      key: ValueKey('queue_${song.id}_$index'),
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Material(
                        color: active
                            ? SoundRubyColors.rubyPrimary
                                .withValues(alpha: isDark ? 0.22 : 0.12)
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: active
                              ? BorderSide(
                                  color: activeColor.withValues(alpha: 0.4),
                                )
                              : BorderSide.none,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          dense: true,
                          horizontalTitleGap: 8,
                          minLeadingWidth: 44,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          leading: ReorderableDragStartListener(
                            index: index,
                            child: SizedBox(
                              width: 44,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.drag_indicator_rounded,
                                    size: 14,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.4),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${index + 1}',
                                      maxLines: 1,
                                      softWrap: false,
                                      textAlign: TextAlign.right,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: active
                                            ? activeColor
                                            : theme.colorScheme.onSurface
                                                .withValues(alpha: 0.6),
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          title: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? activeColor : null,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                DurationFormatter.format(song.duration),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Gỡ khỏi hàng đợi',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 15,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                                onPressed: () =>
                                    controller.removeFromQueue(index),
                              ),
                            ],
                          ),
                          onTap: () => controller.playSong(song),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: isImporting ? null : onAddFiles,
              icon: isImporting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.folder_open_rounded, size: 18),
              label: Text(isImporting ? 'Đang nạp nhạc...' : 'Add files'),
            ),
          ),
        ),
      ],
    );

    if (isSheet) return body;

    return Material(
      color: isDark
          ? Colors.black.withValues(alpha: 0.34)
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.7),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }
}
