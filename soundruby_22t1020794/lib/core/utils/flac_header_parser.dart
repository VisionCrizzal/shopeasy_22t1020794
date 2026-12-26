import 'dart:convert';
import 'dart:typed_data';

/// Kết quả đọc nhanh tiêu đề và metadata nhúng từ dữ liệu nhị phân FLAC thuần Dart.
/// Hoạt động nhất quán trên cả Chrome Web (từ `Uint8List`) lẫn Android/Test.
class FlacParsedInfo {
  const FlacParsedInfo({
    this.sampleRate,
    this.bitDepth,
    this.channels,
    this.duration,
    this.title,
    this.artist,
    this.album,
    this.genre,
    this.lyrics,
    this.coverBytes,
  });

  final int? sampleRate;
  final int? bitDepth;
  final int? channels;
  final Duration? duration;
  final String? title;
  final String? artist;
  final String? album;
  final String? genre;
  final String? lyrics;
  final Uint8List? coverBytes;
}

/// Trình phân tích khối metadata chuẩn FLAC (`fLaC` magic + STREAMINFO / VORBIS_COMMENT / PICTURE).
class FlacHeaderParser {
  FlacHeaderParser._();

  /// Trả về `true` nếu mảng byte bắt đầu bằng chữ ký chuẩn `fLaC`.
  static bool isFlacBytes(Uint8List bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x66 && // f
        bytes[1] == 0x4C && // L
        bytes[2] == 0x61 && // a
        bytes[3] == 0x43; // C
  }

  /// Trả về tổng số byte từ đầu file cho tới hết khối metadata cuối cùng (`isLastBlock == true`),
  /// hoặc `null` nếu dữ liệu hiện tại chưa đọc đủ hết phần header FLAC.
  /// Dùng để dừng stream sớm thay vì đọc thừa hàng MB dữ liệu âm thanh khi import nhiều file FLAC.
  static int? findMetadataEndOffset(Uint8List bytes) {
    if (!isFlacBytes(bytes)) return null;
    int offset = 4;
    while (offset + 4 <= bytes.length) {
      final headerByte = bytes[offset];
      final isLastBlock = (headerByte & 0x80) != 0;
      final blockLength =
          (bytes[offset + 1] << 16) |
          (bytes[offset + 2] << 8) |
          bytes[offset + 3];
      final nextOffset = offset + 4 + blockLength;
      if (nextOffset > bytes.length) return null;
      offset = nextOffset;
      if (isLastBlock) return offset;
    }
    return null;
  }

  /// Đọc thông số kỹ thuật (`sampleRate`, `bitDepth`, `duration`), thẻ Vorbis
  /// (`TITLE`, `ARTIST`, `ALBUM`, `LYRICS`) và ảnh bìa nhúng (`PICTURE`) từ [bytes].
  static FlacParsedInfo? parse(Uint8List bytes, {bool includePicture = true}) {
    if (!isFlacBytes(bytes)) return null;

    int offset = 4;
    int? sampleRate;
    int? bitDepth;
    int? channels;
    Duration? duration;
    String? title;
    String? artist;
    String? album;
    String? genre;
    String? lyrics;
    Uint8List? coverBytes;

    while (offset + 4 <= bytes.length) {
      final headerByte = bytes[offset];
      final isLastBlock = (headerByte & 0x80) != 0;
      final blockType = headerByte & 0x7F;
      final blockLength =
          (bytes[offset + 1] << 16) |
          (bytes[offset + 2] << 8) |
          bytes[offset + 3];
      offset += 4;

      if (offset + blockLength > bytes.length) break;

      if (blockType == 0 && blockLength >= 18) {
        // STREAMINFO block (byte 10..17 chứa sampleRate 20-bit, channels 3-bit, bps 5-bit, totalSamples 36-bit)
        final b10 = bytes[offset + 10];
        final b11 = bytes[offset + 11];
        final b12 = bytes[offset + 12];
        final b13 = bytes[offset + 13];
        final b14 = bytes[offset + 14];
        final b15 = bytes[offset + 15];
        final b16 = bytes[offset + 16];
        final b17 = bytes[offset + 17];

        sampleRate = (b10 << 12) | (b11 << 4) | ((b12 & 0xF0) >> 4);
        channels = ((b12 & 0x0E) >> 1) + 1;
        bitDepth = (((b12 & 0x01) << 4) | ((b13 & 0xF0) >> 4)) + 1;

        // Dùng phép nhân/cộng thay cho `<< 32` để an toàn 100% trên cả Dart Web (JS 32-bit bitwise) và Android/VM
        final totalSamples =
            ((b13 & 0x0F) * 0x100000000) +
            (b14 * 0x1000000) +
            (b15 * 0x10000) +
            (b16 * 0x100) +
            b17;
        if (sampleRate > 0 && totalSamples > 0) {
          final millis = ((totalSamples * 1000) / sampleRate).round();
          duration = Duration(milliseconds: millis);
        }
      } else if (blockType == 4) {
        // VORBIS_COMMENT block (little-endian lengths)
        final tags = _parseVorbisComments(
          Uint8List.sublistView(bytes, offset, offset + blockLength),
        );
        title ??= tags['TITLE'];
        artist ??= tags['ARTIST'] ?? tags['ALBUMARTIST'];
        album ??= tags['ALBUM'];
        genre ??= tags['GENRE'];
        lyrics ??= tags['LYRICS'] ?? tags['UNSYNCEDLYRICS'];
      } else if (blockType == 6 && includePicture && coverBytes == null) {
        // METADATA_BLOCK_PICTURE
        coverBytes = _parsePictureBlock(
          Uint8List.sublistView(bytes, offset, offset + blockLength),
        );
      }

      offset += blockLength;
      if (isLastBlock) break;
    }

    return FlacParsedInfo(
      sampleRate: sampleRate,
      bitDepth: bitDepth,
      channels: channels,
      duration: duration,
      title: title,
      artist: artist,
      album: album,
      genre: genre,
      lyrics: lyrics,
      coverBytes: coverBytes,
    );
  }

  static Map<String, String> _parseVorbisComments(Uint8List block) {
    final result = <String, String>{};
    if (block.length < 8) return result;
    final view = ByteData.sublistView(block);
    int pos = 0;

    final vendorLength = view.getUint32(pos, Endian.little);
    pos += 4 + vendorLength;
    if (pos + 4 > block.length) return result;

    final commentCount = view.getUint32(pos, Endian.little);
    pos += 4;

    for (int i = 0; i < commentCount; i++) {
      if (pos + 4 > block.length) break;
      final len = view.getUint32(pos, Endian.little);
      pos += 4;
      if (pos + len > block.length) break;

      final entry = utf8.decode(
        Uint8List.sublistView(block, pos, pos + len),
        allowMalformed: true,
      );
      pos += len;

      final eq = entry.indexOf('=');
      if (eq > 0) {
        final key = entry.substring(0, eq).trim().toUpperCase();
        final value = entry.substring(eq + 1).trim();
        if (value.isNotEmpty) {
          result.putIfAbsent(key, () => value);
        }
      }
    }
    return result;
  }

  static Uint8List? _parsePictureBlock(Uint8List block) {
    if (block.length < 32) return null;
    final view = ByteData.sublistView(block);
    int pos = 4; // skip pictureType (uint32)
    final mimeLen = view.getUint32(pos, Endian.big);
    pos += 4 + mimeLen;
    if (pos + 4 > block.length) return null;

    final descLen = view.getUint32(pos, Endian.big);
    pos += 4 + descLen;
    pos += 16; // width, height, depth, colors
    if (pos + 4 > block.length) return null;

    final dataLen = view.getUint32(pos, Endian.big);
    pos += 4;
    if (dataLen <= 0 || pos + dataLen > block.length) return null;

    return Uint8List.fromList(Uint8List.sublistView(block, pos, pos + dataLen));
  }
}
