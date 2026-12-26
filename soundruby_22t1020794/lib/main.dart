import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'controllers/audio_player_controller.dart';
import 'controllers/library_store.dart';
import 'core/theme/soundruby_theme.dart';
import 'screens/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Giữ giới hạn bộ nhớ ảnh vừa đủ cho kho bìa album Hi-Res trên điện thoại Android & Web
  PaintingBinding.instance.imageCache
    ..maximumSize = 180
    ..maximumSizeBytes = 80 << 20;

  // Khởi tạo Media Notification & phát nhạc chạy nền cho Android/mobile
  // (trên Chrome Web dùng WebHtml5AudioEngine trực tiếp kèm Web MediaSession API)
  if (!kIsWeb) {
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.soundruby.soundruby_22t1020794.audio',
        androidNotificationChannelName: 'SoundRUBY Audio Playback',
        androidNotificationOngoing: true,
        notificationColor: SoundRubyColors.rubyPrimary,
      );
    } catch (_) {
      // Giữ app chạy bình thường nếu môi trường hiện tại không hỗ trợ background service
    }
  }

  final libraryStore = LibraryStore();
  final audioController = AudioPlayerController(libraryStore: libraryStore);

  await libraryStore.initialize();
  unawaited(audioController.restoreLastPlayback());

  runApp(
    SoundRubyApp(
      libraryStore: libraryStore,
      audioController: audioController,
    ),
  );
}

class SoundRubyApp extends StatelessWidget {
  const SoundRubyApp({
    super.key,
    required this.libraryStore,
    required this.audioController,
  });

  final LibraryStore libraryStore;
  final AudioPlayerController audioController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: libraryStore.themeModeListenable,
      builder: (context, themeMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SoundRUBY — Hi-Res Music Player',
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.mouse,
              PointerDeviceKind.touch,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          theme: SoundRubyTheme.lightTheme,
          darkTheme: SoundRubyTheme.darkTheme,
          themeMode: themeMode,
          home: AppShell(
            libraryStore: libraryStore,
            audioController: audioController,
          ),
        );
      },
    );
  }
}
