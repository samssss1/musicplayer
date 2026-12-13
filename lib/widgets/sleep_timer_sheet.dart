import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/player_service.dart';
import '../theme.dart';

Future<void> showSleepTimerSheet(BuildContext context) async {
  const options = <int>[5, 10, 15, 30, 45, 60, 90];

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final player = ctx.watch<PlayerService>();
      final mode = player.sleepMode;
      final rem = player.sleepRemaining;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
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
                  'Sleep Timer',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ),
              if (mode != SleepMode.off)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: SpotifyColors.green.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bedtime_rounded,
                          color: SpotifyColors.green),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          mode == SleepMode.endOfTrack
                              ? 'Musik akan berhenti di akhir lagu ini.'
                              : 'Berhenti otomatis dalam ${formatDuration(rem ?? Duration.zero)} (fade-out halus).',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      TextButton(
                        onPressed: player.cancelSleep,
                        child: const Text('Matikan'),
                      ),
                    ],
                  ),
                ),
              ListTile(
                leading: Icon(
                  Icons.music_off_rounded,
                  color: mode == SleepMode.endOfTrack
                      ? SpotifyColors.green
                      : SpotifyColors.textSecondary,
                ),
                title: const Text('Akhir lagu saat ini'),
                trailing: mode == SleepMode.endOfTrack
                    ? const Icon(Icons.check_rounded, color: SpotifyColors.green)
                    : null,
                onTap: () {
                  player.sleepAtEndOfTrack();
                  Navigator.pop(ctx);
                },
              ),
              ...options.map(
                (min) => ListTile(
                  leading: const Icon(
                    Icons.timer_outlined,
                    color: SpotifyColors.textSecondary,
                  ),
                  title: Text('$min menit'),
                  onTap: () {
                    player.setSleepTimer(Duration(minutes: min));
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
