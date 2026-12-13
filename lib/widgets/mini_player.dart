import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'cover_art.dart';

class MiniPlayer extends StatelessWidget {
  final VoidCallback onTap;

  const MiniPlayer({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final playerService = context.watch<PlayerService>();
    final lib = context.watch<LibraryService>();
    final track = playerService.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final fav = lib.isFavorite(track.id);
    final playing = playerService.player.playing;
    final palette = SpotifyColors.gradientFor('${track.artist}-${track.album}');
    final cardTint = Color.lerp(SpotifyColors.surfaceElevated, palette.last, 0.38)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Material(
        color: cardTint,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        elevation: 6,
        child: InkWell(
          onTap: onTap,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (details) {
              final v = details.primaryVelocity ?? 0;
              if (v < -250) {
                playerService.next();
              } else if (v > 250) {
                playerService.previous();
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 7, 4, 7),
                  child: Row(
                    children: [
                      CoverArt(
                        artPath: track.artPath,
                        seed: '${track.artist}-${track.album}',
                        size: 42,
                        radius: 6,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: SpotifyColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SpotifyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: fav ? 'Hapus favorit' : 'Sukai',
                        icon: Icon(
                          fav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: fav
                              ? SpotifyColors.green
                              : SpotifyColors.textSecondary,
                          size: 21,
                        ),
                        onPressed: () => lib.toggleFavorite(track.id),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: playing ? 'Jeda' : 'Putar',
                        icon: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: SpotifyColors.textPrimary,
                          size: 28,
                        ),
                        onPressed: playerService.togglePlay,
                      ),
                    ],
                  ),
                ),
                StreamBuilder<Duration>(
                  stream: playerService.player.positionStream,
                  builder: (context, snap) {
                    final pos = snap.data ?? Duration.zero;
                    final dur = playerService.player.duration ?? track.duration;
                    final progress = dur.inMilliseconds > 0
                        ? (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0)
                        : 0.0;
                    return LinearProgressIndicator(
                      value: progress,
                      minHeight: 2.2,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        SpotifyColors.textPrimary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
