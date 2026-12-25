/// Tiện ích định dạng thời lượng và thông số kỹ thuật âm thanh.
class DurationFormatter {
  DurationFormatter._();

  /// Định dạng [duration] thành `m:ss` (hoặc `h:mm:ss` nếu >= 1 giờ).
  static String format(Duration? duration) {
    if (duration == null || duration.isNegative) {
      return '0:00';
    }
    final totalSeconds = duration.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final secStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      final minStr = minutes.toString().padLeft(2, '0');
      return '$hours:$minStr:$secStr';
    }
    return '$minutes:$secStr';
  }

  /// Định dạng tần số lấy mẫu sang dạng gọn giống BitSpring (vd: `96`, `44.1`, `176.4`).
  static String formatSampleRateKhz(int sampleRateHz) {
    final khz = sampleRateHz / 1000.0;
    if (khz == khz.roundToDouble()) {
      return khz.toInt().toString();
    }
    final oneDecimal = khz.toStringAsFixed(1);
    return oneDecimal.endsWith('.0')
        ? oneDecimal.substring(0, oneDecimal.length - 2)
        : oneDecimal;
  }

  /// Định dạng dung lượng file sang `MB` hoặc `KB`.
  static String formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return 'Không rõ';
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  /// Ước lượng bitrate (kbps) từ dung lượng file và thời lượng.
  static int? estimateBitrateKbps({int? fileSizeBytes, Duration? duration}) {
    if (fileSizeBytes == null ||
        fileSizeBytes <= 0 ||
        duration == null ||
        duration.inMilliseconds <= 0) {
      return null;
    }
    final bits = fileSizeBytes * 8;
    final seconds = duration.inMilliseconds / 1000.0;
    return (bits / seconds / 1000.0).round();
  }
}
