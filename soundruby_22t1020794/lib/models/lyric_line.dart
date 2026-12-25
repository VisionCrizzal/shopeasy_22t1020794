/// Một dòng lời bài hát (có thể có mốc thời gian `[mm:ss.xx]` hoặc chỉ văn bản tĩnh).
class LyricLine {
  const LyricLine({
    required this.text,
    this.timestamp,
  });

  final Duration? timestamp;
  final String text;

  bool get isSynced => timestamp != null;
}
