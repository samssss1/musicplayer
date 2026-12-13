import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'cover_art.dart';
import 'track_actions.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final List<Track> contextQueue;
  final int index;
  final Playlist? inPlaylist;
  final Widget? trailingOverride;
  final VoidCallback? onTapOverride;

  const TrackTile({
    super.key,
    required this.track,
    required this.contextQueue,
    required this.index,
    this.inPlaylist,
    this.trailingOverride,
    this.onTapOverride,
  });

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerService>();
    final lib = context.watch<LibraryService>();
    final isCurrent = player.currentTrack?.id == track.id;
    final isPlaying = isCurrent && player.player.playing;
    final isFav = lib.isFavorite(track.id);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Stack(
        alignment: Alignment.center,
        children: [
          CoverArt(
            artPath: track.artPath,
            seed: '${track.artist}-${track.album}',
            size: 48,
            radius: 6,
          ),
          if (isCurrent)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                isPlaying ? Icons.graphic_eq_rounded : Icons.pause_rounded,
                color: SpotifyColors.green,
                size: 22,
              ),
            ),
        ],
      ),
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 15,
          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          color: isCurrent ? SpotifyColors.green : SpotifyColors.textPrimary,
        ),
      ),
      subtitle: Row(
        children: [
          if (track.lyricsPath != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'LIRIK',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: SpotifyColors.textSecondary,
                ),
              ),
            ),
          ],
          if (track.source == 'jamendo') ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: SpotifyColors.green.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'CC',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: SpotifyColors.green,
                ),
              ),
            ),
          ],
          Expanded(
            child: Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: SpotifyColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      trailing: trailingOverride ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isFav)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.favorite_rounded,
                    color: SpotifyColors.green,
                    size: 17,
                  ),
                ),
              if (track.durationMs > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Text(
                    formatDuration(track.duration),
                    style: const TextStyle(
                      fontSize: 12,
                      color: SpotifyColors.textMuted,
                    ),
                  ),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: SpotifyColors.textSecondary,
                  size: 20,
                ),
                onPressed: () =>
                    showTrackActionsSheet(context, track, inPlaylist: inPlaylist),
              ),
            ],
          ),
      onTap: onTapOverride ??
          () {
            if (isCurrent) {
              player.togglePlay();
            } else {
              player.playTracks(contextQueue, index: index);
            }
          },
      onLongPress: () =>
          showTrackActionsSheet(context, track, inPlaylist: inPlaylist),
    );
  }
}
