import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/soundruby_theme.dart';

/// Trích màu chủ đạo ấm từ ảnh bìa album (bytes hoặc asset) để tạo hiệu ứng
/// nền ánh sáng động (`Ambient Glow`) kiểu BitSpring mà không cần plugin native.
class ArtworkColorExtractor {
  ArtworkColorExtractor._();

  static final Map<String, Color> _cache = {};
  static final Map<int, Color> _cacheByCoverIdentity = {};

  /// Lấy màu glow từ cache (theo `cacheKey` hoặc tham chiếu `coverBytes` dùng chung của album)
  /// hoặc giải mã ảnh nhẹ 24x24 để tính màu trung bình có độ bão hòa.
  static Future<Color> extractForSong({
    required String cacheKey,
    Uint8List? coverBytes,
    String? coverAssetPath,
  }) async {
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final coverIdentity =
        (coverBytes != null && coverBytes.isNotEmpty)
            ? identityHashCode(coverBytes)
            : null;
    if (coverIdentity != null) {
      final sharedColor = _cacheByCoverIdentity[coverIdentity];
      if (sharedColor != null) {
        _cache[cacheKey] = sharedColor;
        return sharedColor;
      }
    }

    try {
      Uint8List? bytes = coverBytes;
      if (bytes == null && coverAssetPath != null) {
        final data = await rootBundle.load(coverAssetPath);
        bytes = data.buffer.asUint8List();
      }
      if (bytes == null || bytes.isEmpty) {
        return SoundRubyColors.rubySoft;
      }

      final color = await _dominantColorFromBytes(bytes);
      _cache[cacheKey] = color;
      if (coverIdentity != null) {
        _cacheByCoverIdentity[coverIdentity] = color;
      }
      return color;
    } catch (_) {
      return SoundRubyColors.rubySoft;
    }
  }

  static Future<Color> _dominantColorFromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 24,
      targetHeight: 24,
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    codec.dispose();

    if (byteData == null) return SoundRubyColors.rubySoft;

    final data = byteData.buffer.asUint8List();
    double rSum = 0;
    double gSum = 0;
    double bSum = 0;
    double weightSum = 0;

    for (int i = 0; i + 3 < data.length; i += 4) {
      final r = data[i];
      final g = data[i + 1];
      final b = data[i + 2];
      final a = data[i + 3];
      if (a < 128) continue;

      final maxC = r > g ? (r > b ? r : b) : (g > b ? g : b);
      final minC = r < g ? (r < b ? r : b) : (g < b ? g : b);
      final saturation = maxC == 0 ? 0.0 : (maxC - minC) / maxC;
      final brightness = maxC / 255.0;

      // Ưu tiên điểm ảnh có màu sắc nổi bật hơn nền đen/trắng thuần
      final weight = 0.25 + saturation * 2.5 * (brightness > 0.12 ? 1.0 : 0.2);
      rSum += r * weight;
      gSum += g * weight;
      bSum += b * weight;
      weightSum += weight;
    }

    if (weightSum <= 0) return SoundRubyColors.rubySoft;

    final rawColor = Color.fromARGB(
      255,
      (rSum / weightSum).round().clamp(0, 255),
      (gSum / weightSum).round().clamp(0, 255),
      (bSum / weightSum).round().clamp(0, 255),
    );

    // Giữ sắc độ dịu vừa phải để nền chữ tối luôn dễ đọc
    final hsl = HSLColor.fromColor(rawColor);
    return hsl
        .withSaturation(hsl.saturation.clamp(0.35, 0.72))
        .withLightness(hsl.lightness.clamp(0.24, 0.42))
        .toColor();
  }
}
