import '../../models/lyric_line.dart';

/// Bộ phân tích lời bài hát chuẩn `.lrc` (`[mm:ss.xx]`, nhiều mốc thời gian trên 1 dòng)
/// và tự fallback sang lời văn bản tĩnh khi file không gắn timestamp.
class LrcParser {
  LrcParser._();

  static final RegExp _timestampPattern = RegExp(
    r'\[(\d{1,2}):(\d{2})(?:[.:](\d{1,3}))?\]',
  );
  static final RegExp _metaTagPattern = RegExp(r'^\[[a-zA-Z]+:.*\]$');

  /// Chuyển chuỗi lời bài hát thô thành danh sách [LyricLine] đã sắp theo thời gian.
  static List<LyricLine> parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];

    final syncedLines = <LyricLine>[];
    final plainLines = <LyricLine>[];

    for (final rawLine in raw.split(RegExp(r'\r?\n'))) {
      final trimmed = rawLine.trim();
      if (trimmed.isEmpty) continue;

      final matches = _timestampPattern.allMatches(trimmed).toList();
      if (matches.isNotEmpty) {
        final lyricText = trimmed.replaceAll(_timestampPattern, '').trim();
        if (lyricText.isEmpty) continue;

        for (final match in matches) {
          final minutes = int.parse(match.group(1)!);
          final seconds = int.parse(match.group(2)!);
          final fracRaw = match.group(3);
          int millis = 0;
          if (fracRaw != null) {
            if (fracRaw.length == 1) {
              millis = int.parse(fracRaw) * 100;
            } else if (fracRaw.length == 2) {
              millis = int.parse(fracRaw) * 10;
            } else {
              millis = int.parse(fracRaw.substring(0, 3));
            }
          }
          syncedLines.add(
            LyricLine(
              timestamp: Duration(
                minutes: minutes,
                seconds: seconds,
                milliseconds: millis,
              ),
              text: lyricText,
            ),
          );
        }
      } else if (!_metaTagPattern.hasMatch(trimmed)) {
        plainLines.add(LyricLine(text: trimmed));
      }
    }

    if (syncedLines.isNotEmpty) {
      syncedLines.sort((a, b) => a.timestamp!.compareTo(b.timestamp!));
      return syncedLines;
    }
    return plainLines;
  }

  /// Tìm chỉ số dòng lời bài hát đang khớp với vị trí phát [position].
  static int findActiveIndex(List<LyricLine> lines, Duration position) {
    if (lines.isEmpty || !lines.first.isSynced) return -1;
    int active = -1;
    for (int i = 0; i < lines.length; i++) {
      final ts = lines[i].timestamp;
      if (ts != null && position >= ts) {
        active = i;
      } else {
        break;
      }
    }
    return active;
  }
}
