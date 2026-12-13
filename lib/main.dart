import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';

import 'screens/shell_screen.dart';
import 'services/jamendo_service.dart';
import 'services/library_service.dart';
import 'services/player_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: SpotifyColors.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.samsi.musicplayer.channel.audio',
        androidNotificationChannelName: 'Pemutaran Musik Offline',
        androidNotificationOngoing: true,
        notificationColor: SpotifyColors.green,
      );
    } catch (e) {
      debugPrint('JustAudioBackground init dilewati: $e');
    }
  }

  final library = LibraryService();
  await library.init();

  final player = PlayerService(library);
  try {
    await player.init();
  } catch (e) {
    debugPrint('PlayerService init peringatan: $e');
  }

  final jamendo = JamendoService(library);

  runApp(
    OfflineMusicApp(
      library: library,
      player: player,
      jamendo: jamendo,
    ),
  );
}

class OfflineMusicApp extends StatelessWidget {
  final LibraryService library;
  final PlayerService player;
  final JamendoService jamendo;

  const OfflineMusicApp({
    super.key,
    required this.library,
    required this.player,
    required this.jamendo,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LibraryService>.value(value: library),
        ChangeNotifierProvider<PlayerService>.value(value: player),
        ChangeNotifierProvider<JamendoService>.value(value: jamendo),
      ],
      child: MaterialApp(
        title: 'Offline Music',
        debugShowCheckedModeBanner: false,
        theme: buildSpotifyTheme(),
        home: const ShellScreen(),
      ),
    );
  }
}
