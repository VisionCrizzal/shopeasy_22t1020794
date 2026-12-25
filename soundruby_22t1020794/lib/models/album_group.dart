import 'dart:typed_data';

import 'song.dart';

/// Nhóm Album được tổng hợp tự động từ kho bài hát của SoundRUBY.
class AlbumGroup {
  const AlbumGroup({
    required this.name,
    required this.artist,
    required this.songs,
    this.coverAssetPath,
    this.coverBytes,
  });

  final String name;
  final String artist;
  final List<Song> songs;
  final String? coverAssetPath;
  final Uint8List? coverBytes;

  bool get hasHiRes => songs.any((s) => s.isHiRes);
}
