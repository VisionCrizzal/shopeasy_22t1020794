import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/audio_player_controller.dart';
import '../controllers/library_store.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/utils/soundruby_snackbar.dart';
import '../core/widgets/motion_widgets.dart';
import '../widgets/mini_player_bar.dart';
import '../widgets/queue_panel.dart';
import 'library_screen.dart';
import 'now_playing_screen.dart';
import 'settings_screen.dart';

/// Khung điều hướng chính của **SoundRUBY**:
/// - Nền ánh sáng động (`Ambient Glow`) chuyển màu theo ảnh bìa bài đang phát.
/// - Phím tắt Web/Mac (`Space`, `←/→`, `Shift + ←/→`) tự bỏ qua khi đang nhập văn bản.
/// - Responsive: Desktop/Web mang bố cục kiểu BitSpring (thanh pill trên cùng + cột trái Queue + Mini Player nổi);
///   Mobile dùng bố cục 1 cột gọn + NavigationBar + Queue dạng BottomSheet.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.libraryStore,
    required this.audioController,
  });

  final LibraryStore libraryStore;
  final AudioPlayerController audioController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // 0: Now Playing, 1: Library (mặc định mở vào Library giống ảnh BitSpring), 2: Settings
  int _selectedIndex = 1;

  bool get _isEditingText {
    final primaryFocus = FocusManager.instance.primaryFocus;
    final ctx = primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  Future<void> _handleImportFiles() async {
    final messenger = ScaffoldMessenger.of(context);
    final beforeIds = widget.libraryStore.allSongs.map((s) => s.id).toSet();
    final added = await widget.libraryStore.importFilesFromDevice();
    widget.audioController.syncSongMetadataFromLibrary();

    final newSongs = widget.libraryStore.allSongs
        .where((s) => !beforeIds.contains(s.id))
        .toList();

    if (newSongs.isNotEmpty) {
      if (widget.audioController.queue.isEmpty) {
        await widget.audioController.playQueue(widget.libraryStore.allSongs);
      } else {
        for (final song in newSongs) {
          widget.audioController.addToQueue(song);
        }
      }
    }

    final msg = widget.libraryStore.statusMessage;
    if ((added > 0 || (msg != null && msg.isNotEmpty)) && mounted) {
      showSoundRubySnackBar(
        messenger,
        message: msg ?? 'Đã thêm $added bài hát vào SoundRUBY.',
        actionLabel: newSongs.isNotEmpty ? 'Phát ngay' : null,
        onAction: newSongs.isNotEmpty
            ? () {
                widget.audioController.playSong(newSongs.first);
                if (mounted) setState(() => _selectedIndex = 0);
              }
            : null,
      );
    }
  }

  void _openQueueBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.78,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.audioController,
            widget.libraryStore,
          ]),
          builder: (context, _) => QueuePanel(
            controller: widget.audioController,
            onAddFiles: _handleImportFiles,
            isImporting: widget.libraryStore.isImporting,
            isSheet: true,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.space): () {
          if (!_isEditingText) {
            widget.audioController.togglePlayPause();
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (!_isEditingText) {
            widget.audioController.seekBy(const Duration(seconds: 5));
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (!_isEditingText) {
            widget.audioController.seekBy(const Duration(seconds: -5));
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowRight, shift: true): () {
          if (!_isEditingText) {
            widget.audioController.nextSong();
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true): () {
          if (!_isEditingText) {
            widget.audioController.previousSong();
          }
        },
      },
      child: Focus(
        autofocus: true,
        // Chỉ lớp nền Ambient Glow lắng nghe màu chủ đạo; phần nội dung con không bị rebuild khi đổi màu
        child: ValueListenableBuilder<Color>(
          valueListenable: widget.audioController.ambientColorListenable,
          builder: (context, ambient, child) {
            return AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? SoundRubyMotion.reduced
                  : const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.15, -0.75),
                  radius: 1.35,
                  colors: isDark
                      ? [
                          ambient.withValues(alpha: 0.34),
                          SoundRubyColors.darkBackground,
                        ]
                      : [
                          ambient.withValues(alpha: 0.14),
                          SoundRubyColors.lightBackground,
                        ],
                ),
              ),
              child: child,
            );
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 900;
              final shell = isDesktop
                  ? _buildDesktopShell(context)
                  : _buildMobileShell(context);
              // Chỉ cập nhật snackBarTheme.insetPadding khi trạng thái có bài của audioController đổi
              return ListenableBuilder(
                listenable: widget.audioController,
                builder: (context, child) {
                  final hasMiniPlayer =
                      _selectedIndex != 0 && widget.audioController.hasTrack;
                  final elevateSnackBar =
                      hasMiniPlayer && constraints.maxHeight >= 320;
                  final snackBarBottomInset = elevateSnackBar
                      ? (isDesktop ? 104.0 : 94.0)
                      : 14.0;
                  final currentTheme = Theme.of(context);
                  return Theme(
                    data: currentTheme.copyWith(
                      snackBarTheme: currentTheme.snackBarTheme.copyWith(
                        insetPadding: EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          snackBarBottomInset,
                        ),
                      ),
                    ),
                    child: child!,
                  );
                },
                child: shell,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Bố cục Desktop/Chrome cảm hứng BitSpring (Top pill bar + Queue sidebar + Library + Floating Mini Player).
  Widget _buildDesktopShell(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar giống BitSpring
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Row(
                children: [
                  if (_selectedIndex != 0) ...[
                    const Icon(
                      Icons.diamond_rounded,
                      color: SoundRubyColors.rubyGlow,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SoundRUBY',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(width: 20),
                  ],
                  _DesktopTopNavPill(
                    selectedIndex: _selectedIndex,
                    onSelected: (i) => setState(() => _selectedIndex = i),
                  ),
                  const Spacer(),
                  ListenableBuilder(
                    listenable: widget.audioController,
                    builder: (context, _) {
                      final activeSong = widget.audioController.currentSong;
                      if (activeSong == null) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: theme.colorScheme.outline
                                .withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: activeSong.isHiRes
                                    ? SoundRubyColors.hiResGold
                                    : SoundRubyColors.rubyGlow,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              activeSong.technicalSpecsLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    tooltip: 'Cài đặt',
                    icon: const Icon(Icons.settings_rounded, size: 20),
                    onPressed: () => setState(() => _selectedIndex = 2),
                  ),
                ],
              ),
            ),

            // Phần thân chính + cột Queue bên trái (cách ly RepaintBoundary & phạm vi lắng nghe riêng)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  children: [
                    if (_selectedIndex != 2) ...[
                      SizedBox(
                        width: 268,
                        child: RepaintBoundary(
                          child: ListenableBuilder(
                            listenable: Listenable.merge([
                              widget.audioController,
                              widget.libraryStore.isImportingListenable,
                            ]),
                            builder: (context, _) => QueuePanel(
                              controller: widget.audioController,
                              onAddFiles: _handleImportFiles,
                              isImporting: widget.libraryStore.isImporting,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: _buildCurrentTabBody(),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: ListenableBuilder(
                              listenable: widget.audioController,
                              builder: (context, _) => AnimatedMiniPlayerSlot(
                                visible: _selectedIndex != 0 &&
                                    widget.audioController.hasTrack,
                                child: MiniPlayerBar(
                                  controller: widget.audioController,
                                  onTapOpenNowPlaying: () =>
                                      setState(() => _selectedIndex = 0),
                                  onOpenQueue: _openQueueBottomSheet,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bố cục Mobile cảm ứng 1 tay: tự động ẩn AppBar/logo SoundRUBY khi vào trình phát (`Now Playing`).
  Widget _buildMobileShell(BuildContext context) {
    final isNowPlaying = _selectedIndex == 0;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: isNowPlaying
          ? null
          : AppBar(
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.diamond_rounded,
                    color: SoundRubyColors.rubyGlow,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'SoundRUBY',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              actions: [
                ValueListenableBuilder<bool>(
                  valueListenable: widget.libraryStore.isImportingListenable,
                  builder: (context, isImporting, _) => IconButton(
                    tooltip: 'Add files (FLAC/MP3/.lrc)',
                    icon: isImporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_circle_outline_rounded),
                    onPressed: isImporting ? null : _handleImportFiles,
                  ),
                ),
                IconButton(
                  tooltip: 'Hàng đợi phát',
                  icon: const Icon(Icons.queue_music_rounded),
                  onPressed: _openQueueBottomSheet,
                ),
              ],
            ),
      body: Stack(
        children: [
          Positioned.fill(child: _buildCurrentTabBody()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ListenableBuilder(
              listenable: widget.audioController,
              builder: (context, _) => AnimatedMiniPlayerSlot(
                visible:
                    _selectedIndex != 0 && widget.audioController.hasTrack,
                child: MiniPlayerBar(
                  controller: widget.audioController,
                  onTapOpenNowPlaying: () =>
                      setState(() => _selectedIndex = 0),
                  onOpenQueue: _openQueueBottomSheet,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.album_outlined),
            selectedIcon: Icon(Icons.album_rounded),
            label: 'Now Playing',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music_rounded),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTabBody() {
    return IndexedStack(
      index: _selectedIndex,
      children: [
        RepaintBoundary(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.audioController,
              widget.libraryStore.favoritesVersionListenable,
            ]),
            builder: (context, _) => NowPlayingScreen(
              libraryStore: widget.libraryStore,
              audioController: widget.audioController,
              onOpenQueue: _openQueueBottomSheet,
              onAddFiles: _handleImportFiles,
            ),
          ),
        ),
        RepaintBoundary(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.libraryStore,
              widget.audioController,
            ]),
            builder: (context, _) => LibraryScreen(
              libraryStore: widget.libraryStore,
              audioController: widget.audioController,
              onAddFiles: _handleImportFiles,
            ),
          ),
        ),
        RepaintBoundary(
          child: ListenableBuilder(
            listenable: widget.libraryStore,
            builder: (context, _) => SettingsScreen(
              libraryStore: widget.libraryStore,
              onAddFiles: _handleImportFiles,
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopTopNavPill extends StatelessWidget {
  const _DesktopTopNavPill({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const labels = ['Now Playing', 'Library', 'Settings'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.75),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < labels.length; i++)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? (isDark
                            ? Colors.white.withValues(alpha: 0.14)
                            : SoundRubyColors.rubyPrimary
                                .withValues(alpha: 0.14))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    labels[i],
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: selectedIndex == i
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: selectedIndex == i
                          ? (isDark
                              ? Colors.white
                              : SoundRubyColors.rubyPrimary)
                          : theme.colorScheme.onSurface
                              .withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
