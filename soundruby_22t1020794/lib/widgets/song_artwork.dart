import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';

/// Hiển thị ảnh bìa bài hát/album (ưu tiên bytes nhúng trong file FLAC/MP3,
/// sau đó đến asset mặc định, cuối cùng là nền đĩa Ruby fallback).
class SongArtwork extends StatelessWidget {
  const SongArtwork({
    super.key,
    this.coverBytes,
    this.coverAssetPath,
    this.size = 44,
    this.borderRadius = 10,
    this.isActive = false,
  });

  final Uint8List? coverBytes;
  final String? coverAssetPath;
  final double size;
  final double borderRadius;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final safeSize = size.isFinite && size > 0 ? size : 48.0;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Giải mã ảnh vừa đúng kích thước hiển thị thực tế để tránh ngốn GPU/RAM khi nạp nhiều ảnh bìa FLAC độ phân giải cao
    final decodePx = (safeSize * dpr).round().clamp(48, 640);
    final borderColor = isActive
        ? SoundRubyColors.rubyGlow
        : Theme.of(context).colorScheme.outline.withValues(alpha: 0.6);

    Widget imageChild;
    if (coverBytes != null && coverBytes!.isNotEmpty) {
      imageChild = Image.memory(
        coverBytes!,
        width: safeSize,
        height: safeSize,
        cacheWidth: decodePx,
        cacheHeight: decodePx,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _FallbackArtwork(size: safeSize),
      );
    } else if (coverAssetPath != null) {
      imageChild = Image.asset(
        coverAssetPath!,
        width: safeSize,
        height: safeSize,
        cacheWidth: decodePx,
        cacheHeight: decodePx,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _FallbackArtwork(size: safeSize),
      );
    } else {
      imageChild = _FallbackArtwork(size: safeSize);
    }

    return Container(
      width: safeSize,
      height: safeSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor,
          width: isActive ? 1.5 : 1,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: SoundRubyColors.rubyPrimary.withValues(alpha: 0.35),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: imageChild,
      ),
    );
  }
}

class _FallbackArtwork extends StatelessWidget {
  const _FallbackArtwork({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            SoundRubyColors.rubySoft,
            SoundRubyColors.darkSurface,
          ],
        ),
      ),
      child: Icon(
        Icons.album_rounded,
        size: size * 0.48,
        color: SoundRubyColors.rubyGlow.withValues(alpha: 0.85),
      ),
    );
  }
}
