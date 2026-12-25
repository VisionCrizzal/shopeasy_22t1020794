import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';
import '../core/utils/duration_formatter.dart';
import '../core/utils/lrc_parser.dart';
import '../core/widgets/empty_state_view.dart';
import '../models/lyric_line.dart';

/// Khung hiển thị lời bài hát (hỗ trợ `.lrc` đồng bộ tự cuộn chính xác bằng `Scrollable.ensureVisible`
/// không bị trôi/cắt mất dòng trên cùng, hỗ trợ bấm câu để tua nhanh, lời tĩnh & trạng thái trống).
class LyricsView extends StatefulWidget {
  const LyricsView({
    super.key,
    required this.lines,
    required this.position,
    required this.onSeek,
    this.onImportLrc,
  });

  final List<LyricLine> lines;
  final Duration position;
  final ValueChanged<Duration> onSeek;
  final VoidCallback? onImportLrc;

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  final ScrollController _scrollController = ScrollController();
  List<GlobalKey> _lineKeys = const [];
  int _lastActiveIndex = -1;

  @override
  void initState() {
    super.initState();
    _syncLineKeys();
    final initialActive =
        LrcParser.findActiveIndex(widget.lines, widget.position);
    if (initialActive >= 0) {
      _lastActiveIndex = initialActive;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToLine(initialActive, animate: false);
      });
    }
  }

  @override
  void didUpdateWidget(covariant LyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lines.length != widget.lines.length ||
        !identical(oldWidget.lines, widget.lines)) {
      _syncLineKeys();
      _lastActiveIndex = -1;
    }

    final activeIndex = LrcParser.findActiveIndex(widget.lines, widget.position);
    if (activeIndex != _lastActiveIndex && activeIndex >= 0) {
      _lastActiveIndex = activeIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToLine(activeIndex, animate: true);
      });
    }
  }

  void _syncLineKeys() {
    _lineKeys = List<GlobalKey>.generate(
      widget.lines.length,
      (_) => GlobalKey(),
    );
  }

  void _scrollToLine(int index, {required bool animate}) {
    if (index < 0 || index >= _lineKeys.length) return;
    final itemContext = _lineKeys[index].currentContext;
    if (itemContext == null) return;

    // Đặt câu đang hát ở khoảng 32% từ mép trên khung Lyrics (luôn rõ ràng, không bị trôi quá mép trên)
    Scrollable.ensureVisible(
      itemContext,
      alignment: 0.32,
      alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      duration: animate ? const Duration(milliseconds: 320) : Duration.zero,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lines.isEmpty) {
      return EmptyStateView(
        icon: Icons.lyrics_outlined,
        title: 'Chưa có lời bài hát',
        message:
            'SoundRUBY tự đọc lời nhúng trong file FLAC/MP3 hoặc file .lrc cùng tên. Bạn cũng có thể nạp file .lrc qua nút Add files.',
        actionLabel: widget.onImportLrc != null ? 'Nạp file .lrc' : null,
        onAction: widget.onImportLrc,
      );
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor =
        isDark ? SoundRubyColors.rubyGlow : SoundRubyColors.rubyPrimary;
    final activeIndex = LrcParser.findActiveIndex(widget.lines, widget.position);
    final isSynced = widget.lines.first.isSynced;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int index = 0; index < widget.lines.length; index++)
              _buildLineItem(
                context: context,
                index: index,
                line: widget.lines[index],
                isActive: isSynced && index == activeIndex,
                isSynced: isSynced,
                activeColor: activeColor,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineItem({
    required BuildContext context,
    required int index,
    required LyricLine line,
    required bool isActive,
    required bool isSynced,
    required Color activeColor,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      key: _lineKeys[index],
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: isActive
          ? BoxDecoration(
              color: activeColor.withValues(alpha: isDark ? 0.14 : 0.09),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: line.timestamp != null
              ? () => widget.onSeek(line.timestamp!)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (line.timestamp != null)
                  SizedBox(
                    width: 44,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        DurationFormatter.format(line.timestamp),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isActive
                              ? activeColor
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.42),
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w400,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: (isActive
                            ? theme.textTheme.titleMedium
                            : theme.textTheme.bodyLarge)!
                        .copyWith(
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive
                          ? activeColor
                          : theme.colorScheme.onSurface.withValues(
                              alpha: isSynced ? 0.62 : 0.88,
                            ),
                      height: 1.45,
                    ),
                    child: Text(line.text),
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
