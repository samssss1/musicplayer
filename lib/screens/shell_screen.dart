import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/library_service.dart';
import '../theme.dart';
import '../widgets/equalizer_sheet.dart';
import '../widgets/import_helper.dart';
import '../widgets/mini_player.dart';
import '../widgets/sleep_timer_sheet.dart';
import 'discover_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'now_playing_screen.dart';
import 'search_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final lib = context.read<LibraryService>();
      if (lib.loaded && !lib.busy) {
        lib.rescan(silent: true);
      }
    }
  }

  Future<void> _showSettingsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final lib = ctx.watch<LibraryService>();
        final withLyrics =
            lib.tracks.where((t) => t.lyricsPath != null).length;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Text(
                    'Pengaturan & Alat Audio',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    '${lib.tracks.length} lagu • ${lib.playlists.length} playlist • $withLyrics lirik (.lrc)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: SpotifyColors.textSecondary,
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.equalizer_rounded,
                      color: SpotifyColors.green),
                  title: const Text('Equalizer'),
                  subtitle: const Text('Preset suara & pengaturan pita dB'),
                  onTap: () {
                    Navigator.pop(ctx);
                    showEqualizerSheet(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bedtime_outlined,
                      color: SpotifyColors.green),
                  title: const Text('Sleep Timer'),
                  subtitle: const Text('Hentikan musik otomatis saat tidur'),
                  onTap: () {
                    Navigator.pop(ctx);
                    showSleepTimerSheet(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.library_add_rounded),
                  title: const Text('Impor File Musik / Lirik (.lrc)'),
                  subtitle: const Text('MP3, M4A, FLAC, WAV, OGG, OPUS, AAC'),
                  onTap: () {
                    Navigator.pop(ctx);
                    pickAndImportMusic(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Pindai Ulang Folder Musik'),
                  subtitle: Text(
                    lib.loaded ? lib.musicDir.path : 'Memuat…',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final added = await lib.rescan();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            added > 0
                                ? 'Ditemukan $added lagu baru.'
                                : 'Pemindaian selesai (${lib.tracks.length} lagu).',
                          ),
                        ),
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.vpn_key_outlined),
                  title: const Text('Jamendo Client ID'),
                  subtitle: Text(
                    lib.jamendoClientId.isEmpty
                        ? 'Belum diatur (opsional untuk unduh musik CC)'
                        : 'Terhubung (${lib.jamendoClientId})',
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    showJamendoClientIdDialog(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryService>();

    final pages = [
      HomeScreen(
        onGoToDiscover: () => setState(() => _index = 3),
        onGoToLibrary: () => setState(() => _index = 2),
        onOpenSettings: () => _showSettingsSheet(context),
      ),
      const SearchScreen(),
      const LibraryScreen(),
      const DiscoverScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _index, children: pages),
          if (lib.busy)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Material(
                  color: SpotifyColors.surfaceHighlight,
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            lib.busyLabel ?? 'Memproses…',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00121212),
              Color(0xE6121212),
              SpotifyColors.bg,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MiniPlayer(onTap: () => openNowPlayingScreen(context)),
              BottomNavigationBar(
                currentIndex: _index,
                onTap: (i) => setState(() => _index = i),
                type: BottomNavigationBarType.fixed,
                backgroundColor: SpotifyColors.bg,
                selectedItemColor: SpotifyColors.textPrimary,
                unselectedItemColor: SpotifyColors.textMuted,
                selectedFontSize: 11.5,
                unselectedFontSize: 11.5,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home_filled),
                    label: 'Beranda',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.search_rounded),
                    activeIcon: Icon(Icons.saved_search_rounded),
                    label: 'Cari',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.library_music_outlined),
                    activeIcon: Icon(Icons.library_music_rounded),
                    label: 'Koleksi',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.explore_outlined),
                    activeIcon: Icon(Icons.explore_rounded),
                    label: 'Jelajah',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
