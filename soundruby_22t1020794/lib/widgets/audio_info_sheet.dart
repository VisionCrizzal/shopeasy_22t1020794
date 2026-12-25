import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';
import '../core/utils/duration_formatter.dart';
import '../models/song.dart';
import 'song_artwork.dart';

/// BottomSheet hiển thị chi tiết thông số kỹ thuật file âm thanh (`Audio Info`):
/// định dạng, bit-depth / sample-rate, ước lượng bitrate, dung lượng, nguồn file.
class AudioInfoSheet extends StatelessWidget {
  const AudioInfoSheet({
    super.key,
    required this.song,
  });

  final Song song;

  static Future<void> show(BuildContext context, Song song) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AudioInfoSheet(song: song),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bitrate = song.effectiveBitrateKbps;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SongArtwork(
                  coverBytes: song.coverBytes,
                  coverAssetPath: song.coverAssetPath,
                  size: 56,
                  borderRadius: 12,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${song.artist} • ${song.album}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (song.isHiRes)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: SoundRubyColors.hiResGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: SoundRubyColors.hiResGold.withValues(alpha: 0.5),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.high_quality_rounded,
                      size: 16,
                      color: SoundRubyColors.hiResGold,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Hi-Res Lossless Audio',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: SoundRubyColors.hiResGold,
                      ),
                    ),
                  ],
                ),
              ),
            _SpecRow(label: 'Định dạng', value: song.technicalSpecsLabel),
            _SpecRow(
              label: 'Kênh âm thanh',
              value: song.channels == 1
                  ? 'Mono (1 kênh)'
                  : song.channels == 2
                      ? 'Stereo (2 kênh)'
                      : song.channels != null
                          ? '${song.channels} kênh'
                          : 'Stereo',
            ),
            _SpecRow(
              label: 'Bitrate ước lượng',
              value: bitrate != null ? '$bitrate kbps' : 'Không rõ',
            ),
            _SpecRow(
              label: 'Thời lượng',
              value: DurationFormatter.format(song.duration),
            ),
            _SpecRow(
              label: 'Dung lượng file',
              value: DurationFormatter.formatFileSize(song.fileSizeBytes),
            ),
            _SpecRow(
              label: 'Nguồn nhạc',
              value: switch (song.sourceType) {
                SongSourceType.asset => 'Demo nhúng sẵn trong app',
                SongSourceType.deviceFile => 'Bộ nhớ thiết bị',
                SongSourceType.webBlob => 'File chọn từ máy (Chrome Web)',
              },
            ),
            if (song.filePath != null && song.filePath!.isNotEmpty)
              _SpecRow(label: 'Đường dẫn / Tên file', value: song.filePath!),
          ],
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
