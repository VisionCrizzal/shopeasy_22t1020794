import 'dart:typed_data';

import 'song.dart';

/// Nhóm Nghệ sĩ được tổng hợp tự động từ kho bài hát của SoundRUBY.
class ArtistGroup {
  const ArtistGroup({
    required this.name,
    required this.songs,
    required this.albumCount,
    this.coverAssetPath,
    this.coverBytes,
  });

  final String name;
  final List<Song> songs;
  final int albumCount;
  final String? coverAssetPath;
  final Uint8List? coverBytes;

  bool get hasHiRes => songs.any((s) => s.isHiRes);
}
