import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';

String _formatFreq(double hz) {
  if (hz >= 1000) {
    final k = hz / 1000;
    return '${k == k.roundToDouble() ? k.round() : k.toStringAsFixed(1)}kHz';
  }
  return '${hz.round()}Hz';
}

Future<void> showEqualizerSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final player = ctx.watch<PlayerService>();
      final lib = ctx.watch<LibraryService>();
      final eq = player.equalizer;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (eq == null) ...[
                const Row(
                  children: [
                    Icon(Icons.equalizer_rounded, color: SpotifyColors.green),
                    SizedBox(width: 10),
                    Text(
                      'Equalizer',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Equalizer perangkat keras menggunakan mesin AudioEffect Android, sehingga pita frekuensi akan muncul otomatis saat aplikasi dijalankan di perangkat Android.',
                  style: TextStyle(
                    color: SpotifyColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ] else ...[
                StreamBuilder<bool>(
                  stream: eq.enabledStream,
                  initialData: eq.enabled,
                  builder: (_, snap) {
                    final enabled = snap.data ?? false;
                    return Row(
                      children: [
                        const Icon(
                          Icons.equalizer_rounded,
                          color: SpotifyColors.green,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Equalizer Audio',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Switch(
                          value: enabled,
                          activeThumbColor: SpotifyColors.green,
                          onChanged: (v) => player.setEqEnabled(v),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                FutureBuilder<AndroidEqualizerParameters>(
                  future: eq.parameters,
                  builder: (_, snap) {
                    if (!snap.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'Putar salah satu lagu terlebih dahulu untuk mengaktifkan pita frekuensi perangkat.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: SpotifyColors.textSecondary),
                          ),
                        ),
                      );
                    }
                    final params = snap.data!;
                    final activePreset =
                        (lib.settings['eqPreset'] ?? '') as String;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 38,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: eqPresets.keys.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final name = eqPresets.keys.elementAt(i);
                              return ChoiceChip(
                                label: Text(name),
                                selected: activePreset == name,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    player.applyPreset(name, params),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 220,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: params.bands.map((band) {
                              return StreamBuilder<double>(
                                stream: band.gainStream,
                                initialData: band.gain,
                                builder: (_, gSnap) {
                                  final gain = gSnap.data ?? 0.0;
                                  return Column(
                                    children: [
                                      Text(
                                        '${gain >= 0 ? '+' : ''}${gain.toStringAsFixed(1)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: SpotifyColors.textSecondary,
                                        ),
                                      ),
                                      Expanded(
                                        child: RotatedBox(
                                          quarterTurns: 3,
                                          child: Slider(
                                            min: params.minDecibels,
                                            max: params.maxDecibels,
                                            value: gain.clamp(
                                              params.minDecibels,
                                              params.maxDecibels,
                                            ),
                                            activeColor: SpotifyColors.green,
                                            onChanged: (v) {
                                              lib.settings['eqPreset'] = '';
                                              player.setBandGain(band, v);
                                            },
                                            onChangeEnd: (_) => player.saveEq(),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatFreq(band.centerFrequency),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: SpotifyColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
