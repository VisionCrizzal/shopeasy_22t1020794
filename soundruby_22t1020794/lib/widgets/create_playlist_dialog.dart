import 'package:flutter/material.dart';

import '../controllers/library_store.dart';
import '../core/utils/soundruby_snackbar.dart';
import '../models/playlist.dart';
import '../models/song.dart';

/// Hộp thoại tạo hoặc đổi tên Playlist có Form Validator tiếng Việt.
class CreatePlaylistDialog extends StatefulWidget {
  const CreatePlaylistDialog({
    super.key,
    required this.store,
    this.editingPlaylist,
  });

  final LibraryStore store;
  final Playlist? editingPlaylist;

  static Future<String?> show(
    BuildContext context, {
    required LibraryStore store,
    Playlist? editingPlaylist,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => CreatePlaylistDialog(
        store: store,
        editingPlaylist: editingPlaylist,
      ),
    );
  }

  @override
  State<CreatePlaylistDialog> createState() => _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends State<CreatePlaylistDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.editingPlaylist?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_nameController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editingPlaylist != null;
    return AlertDialog(
      title: Text(isEdit ? 'Đổi tên Playlist' : 'Tạo Playlist mới'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(
            labelText: 'Tên Playlist',
            hintText: 'Ví dụ: FLAC Đêm khuya, Chill cuối tuần...',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            final trimmed = value?.trim() ?? '';
            if (trimmed.isEmpty) {
              return 'Vui lòng nhập tên Playlist';
            }
            if (trimmed.length < 2) {
              return 'Tên Playlist cần ít nhất 2 ký tự';
            }
            if (widget.store.hasPlaylistWithName(
              trimmed,
              excludeId: widget.editingPlaylist?.id,
            )) {
              return 'Tên Playlist này đã tồn tại';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEdit ? 'Lưu tên' : 'Tạo mới'),
        ),
      ],
    );
  }
}

/// BottomSheet chọn Playlist để thêm 1 bài hát (hỗ trợ tạo nhanh Playlist mới ngay trong sheet).
class AddToPlaylistSheet extends StatelessWidget {
  const AddToPlaylistSheet({
    super.key,
    required this.store,
    required this.song,
  });

  final LibraryStore store;
  final Song song;

  static Future<void> show(
    BuildContext context, {
    required LibraryStore store,
    required Song song,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => AddToPlaylistSheet(store: store, song: song),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playlists = store.playlists;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thêm "${song.title}" vào Playlist',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.add_rounded)),
              title: const Text('Tạo Playlist mới'),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final name = await CreatePlaylistDialog.show(
                  context,
                  store: store,
                );
                if (name == null) return;
                await store.createPlaylist(name, initialSongIds: [song.id]);
                if (navigator.mounted) navigator.pop();
                showSoundRubySnackBar(
                  messenger,
                  message: 'Đã tạo "$name" và thêm "${song.title}"',
                );
              },
            ),
            if (playlists.isNotEmpty) const Divider(),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: playlists.length,
                itemBuilder: (context, index) {
                  final playlist = playlists[index];
                  final alreadyIn = playlist.songIds.contains(song.id);
                  return ListTile(
                    leading: const Icon(Icons.queue_music_rounded),
                    title: Text(playlist.name),
                    subtitle: Text('${playlist.songIds.length} bài hát'),
                    trailing: alreadyIn
                        ? const Icon(Icons.check_circle_rounded, size: 20)
                        : null,
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      final added = await store.addSongToPlaylist(
                        playlist.id,
                        song.id,
                      );
                      if (navigator.mounted) navigator.pop();
                      showSoundRubySnackBar(
                        messenger,
                        message: added
                            ? 'Đã thêm vào "${playlist.name}"'
                            : 'Bài hát đã có sẵn trong "${playlist.name}"',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
