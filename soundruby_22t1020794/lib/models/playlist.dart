/// Playlist cá nhân của người dùng (lưu bền vững bằng `shared_preferences`).
class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    required this.songIds,
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<String> songIds;
  final DateTime createdAt;

  Playlist copyWith({
    String? name,
    List<String>? songIds,
  }) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      songIds: songIds ?? this.songIds,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'songIds': songIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final rawIds = json['songIds'];
    final songIds = rawIds is List
        ? rawIds.whereType<String>().toList()
        : <String>[];
    final parsedDate = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    return Playlist(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Playlist mới',
      songIds: songIds,
      createdAt: parsedDate ?? DateTime.now(),
    );
  }
}
