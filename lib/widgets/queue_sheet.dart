import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/player_service.dart';
import '../theme.dart';
import 'cover_art.dart';

Future<void> showQueueSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final player = ctx.watch<PlayerService>();
      final queue = player.queue;
      final currentPos = player.currentQueuePosition;
      final shuffleOn = player.player.shuffleModeEnabled;

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Antrean Pemutaran',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          shuffleOn
                              ? '${queue.length} lagu • Mode acak aktif'
                              : '${queue.length} lagu • Geser untuk mengubah urutan',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SpotifyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Mode acak',
                    icon: Icon(
                      Icons.shuffle_rounded,
                      color: shuffleOn
                          ? SpotifyColors.green
                          : SpotifyColors.textSecondary,
                    ),
                    onPressed: player.toggleShuffle,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: queue.isEmpty
                  ? const Center(
                      child: Text(
                        'Antrean kosong.',
                        style: TextStyle(color: SpotifyColors.textSecondary),
                      ),
                    )
                  : shuffleOn
                      ? ListView.builder(
                          controller: scrollCtrl,
                          itemCount: queue.length,
                          itemBuilder: (_, i) =>
                              _buildQueueTile(player, queue[i], i, currentPos, false),
                        )
                      : ReorderableListView.builder(
                          scrollController: scrollCtrl,
                          itemCount: queue.length,
                          onReorderItem: (oldIndex, newIndex) =>
                              player.moveInQueue(oldIndex, newIndex),
                          itemBuilder: (_, i) =>
                              _buildQueueTile(player, queue[i], i, currentPos, true),
                        ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildQueueTile(
  PlayerService player,
  dynamic track,
  int index,
  int currentPos,
  bool reorderable,
) {
  final isCurrent = index == currentPos;
  return ListTile(
    key: ValueKey('q_${track.id}_$index'),
    leading: CoverArt(
      artPath: track.artPath,
      seed: '${track.artist}-${track.album}',
      size: 44,
      radius: 6,
    ),
    title: Text(
      track.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
        color: isCurrent ? SpotifyColors.green : SpotifyColors.textPrimary,
      ),
    ),
    subtitle: Text(
      track.artist,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12.5, color: SpotifyColors.textSecondary),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Hapus dari antrean',
          icon: const Icon(Icons.close_rounded, size: 19),
          onPressed: () => player.removeFromQueue(index),
        ),
        if (reorderable)
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(
              Icons.drag_handle_rounded,
              color: SpotifyColors.textMuted,
            ),
          ),
      ],
    ),
    onTap: () => player.jumpTo(index),
  );
}
