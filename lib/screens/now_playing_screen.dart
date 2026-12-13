import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/equalizer_sheet.dart';
import '../widgets/lyrics_view.dart';
import '../widgets/queue_sheet.dart';
import '../widgets/sleep_timer_sheet.dart';
import '../widgets/track_actions.dart';

Future<void> openNowPlayingScreen(BuildContext context) async {
  await Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (_, animation, _) => const NowPlayingScreen(),
      transitionsBuilder: (_, animation, _, child) {
        final offset = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
        return SlideTransition(position: offset, child: child);
      },
    ),
  );
}

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _showLyrics = false;
  double? _dragMs;

  @override
  Widget build(BuildContext context) {
    final playerService = context.watch<PlayerService>();
    final lib = context.watch<LibraryService>();
    final track = playerService.currentTrack;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: Text(
            'Tidak ada lagu yang sedang diputar.',
            style: TextStyle(color: SpotifyColors.textSecondary),
          ),
        ),
      );
    }

    final palette = SpotifyColors.gradientFor('${track.artist}-${track.album}');
    final fav = lib.isFavorite(track.id);
    final playing = playerService.player.playing;
    final shuffle = playerService.player.shuffleModeEnabled;
    final loop = playerService.player.loopMode;
    final sleepActive = playerService.sleepMode != SleepMode.off;
    final sleepRem = playerService.sleepRemaining;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.55, 1.0],
            colors: [
              Color.lerp(palette.first, Colors.black, 0.35)!,
              Color.lerp(palette.last, SpotifyColors.bg, 0.65)!,
              SpotifyColors.bg,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              children: [
                // Bar atas
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Tutup',
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 32,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'MEMUTAR DARI KOLEKSI OFFLINE',
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              track.album,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Opsi lagu',
                        icon: const Icon(Icons.more_vert_rounded),
                        onPressed: () => showTrackActionsSheet(context, track),
                      ),
                    ],
                  ),
                ),

                // Area tengah: Sampul Album atau Lirik Sinkron
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: _showLyrics
                          ? LyricsView(
                              key: ValueKey('lyrics_${track.id}'),
                              track: track,
                            )
                          : GestureDetector(
                              key: ValueKey('art_${track.id}'),
                              onHorizontalDragEnd: (d) {
                                final v = d.primaryVelocity ?? 0;
                                if (v < -250) {
                                  playerService.next();
                                } else if (v > 250) {
                                  playerService.previous();
                                }
                              },
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.5),
                                          blurRadius: 28,
                                          offset: const Offset(0, 14),
                                        ),
                                      ],
                                    ),
                                    child: CoverArt(
                                      artPath: track.artPath,
                                      seed: '${track.artist}-${track.album}',
                                      size: 340,
                                      radius: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),

                // Judul lagu, artis & tombol suka
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            track.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: fav ? 'Hapus dari favorit' : 'Tambah ke favorit',
                      icon: Icon(
                        fav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: fav ? SpotifyColors.green : Colors.white,
                        size: 28,
                      ),
                      onPressed: () => lib.toggleFavorite(track.id),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Slider posisi lagu
                StreamBuilder<Duration>(
                  stream: playerService.player.positionStream,
                  builder: (_, snap) {
                    final pos = snap.data ?? playerService.player.position;
                    final dur =
                        playerService.player.duration ?? track.duration;
                    final maxMs = dur.inMilliseconds > 0
                        ? dur.inMilliseconds.toDouble()
                        : 1.0;
                    final currentMs = (_dragMs ?? pos.inMilliseconds.toDouble())
                        .clamp(0.0, maxMs);

                    return Column(
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 14,
                            ),
                          ),
                          child: Slider(
                            min: 0,
                            max: maxMs,
                            value: currentMs,
                            onChanged: (v) => setState(() => _dragMs = v),
                            onChangeEnd: (v) async {
                              setState(() => _dragMs = null);
                              await playerService.player
                                  .seek(Duration(milliseconds: v.round()));
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatDuration(
                                  Duration(milliseconds: currentMs.round()),
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                formatDuration(dur),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),

                // Kontrol utama pemutaran
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Acak',
                      icon: Icon(
                        Icons.shuffle_rounded,
                        color: shuffle ? SpotifyColors.green : Colors.white70,
                        size: 25,
                      ),
                      onPressed: playerService.toggleShuffle,
                    ),
                    IconButton(
                      tooltip: 'Sebelumnya',
                      icon: const Icon(
                        Icons.skip_previous_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                      onPressed: playerService.previous,
                    ),
                    GestureDetector(
                      onTap: playerService.togglePlay,
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.black,
                          size: 38,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Berikutnya',
                      icon: const Icon(
                        Icons.skip_next_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                      onPressed: playerService.next,
                    ),
                    IconButton(
                      tooltip: 'Ulangi',
                      icon: Icon(
                        loop == LoopMode.one
                            ? Icons.repeat_one_rounded
                            : Icons.repeat_rounded,
                        color: loop != LoopMode.off
                            ? SpotifyColors.green
                            : Colors.white70,
                        size: 25,
                      ),
                      onPressed: playerService.cycleRepeat,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Bar alat bawah: Lirik, Equalizer, Sleep Timer, Antrean
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: _showLyrics
                              ? SpotifyColors.green
                              : Colors.white70,
                        ),
                        onPressed: () =>
                            setState(() => _showLyrics = !_showLyrics),
                        icon: const Icon(Icons.lyrics_outlined, size: 20),
                        label: Text(
                          _showLyrics ? 'Sampul' : 'Lirik',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Equalizer',
                        icon: Icon(
                          Icons.equalizer_rounded,
                          color: lib.settings['eqEnabled'] == true
                              ? SpotifyColors.green
                              : Colors.white70,
                        ),
                        onPressed: () => showEqualizerSheet(context),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => showSleepTimerSheet(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bedtime_outlined,
                                size: 21,
                                color: sleepActive
                                    ? SpotifyColors.green
                                    : Colors.white70,
                              ),
                              if (sleepActive) ...[
                                const SizedBox(width: 4),
                                Text(
                                  playerService.sleepMode ==
                                          SleepMode.endOfTrack
                                      ? 'Akhir'
                                      : formatDuration(
                                          sleepRem ?? Duration.zero,
                                        ),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: SpotifyColors.green,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Antrean',
                        icon: const Icon(
                          Icons.queue_music_rounded,
                          color: Colors.white70,
                        ),
                        onPressed: () => showQueueSheet(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
