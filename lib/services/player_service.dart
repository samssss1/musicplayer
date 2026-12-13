import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../models/track.dart';
import 'library_service.dart';

/// Preset equalizer (dB) untuk 5 pita; disesuaikan otomatis ke jumlah pita perangkat.
const eqPresets = <String, List<double>>{
  'Datar': [0, 0, 0, 0, 0],
  'Bass Boost': [6, 4, 0, 0, 0],
  'Vokal': [-2, 0, 3, 4, 1],
  'Treble': [0, 0, 0, 3, 6],
  'Pop': [-1, 2, 4, 2, -1],
  'Rock': [4, 2, -1, 2, 4],
  'Akustik': [3, 1, 1, 2, 2],
  'Elektronik': [5, 3, 0, 2, 4],
};

enum SleepMode { off, timer, endOfTrack }

/// Mengelola pemutaran, antrean, shuffle/repeat, equalizer, dan sleep timer.
class PlayerService extends ChangeNotifier {
  final LibraryService library;
  final AndroidEqualizer? equalizer = (!kIsWeb && Platform.isAndroid) ? AndroidEqualizer() : null;
  late final AudioPlayer player;

  final _subs = <StreamSubscription>[];
  String? _lastMarkedId;

  PlayerService(this.library) {
    player = AudioPlayer(
      audioPipeline: AudioPipeline(
        androidAudioEffects: [?equalizer],
      ),
    );
  }

  bool get eqSupported => equalizer != null;

  Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _subs.add(player.currentIndexStream.listen((_) {
      final t = currentTrack;
      if (t != null && t.id != _lastMarkedId) {
        _lastMarkedId = t.id;
        library.markPlayed(t.id);
      }
      if (sleepMode == SleepMode.endOfTrack && _endOfTrackArmed) {
        _endOfTrackArmed = false;
        player.pause();
        cancelSleep();
      }
      notifyListeners();
    }));
    _subs.add(player.playingStream.listen((_) => notifyListeners()));
    _subs.add(player.shuffleModeEnabledStream.listen((_) => notifyListeners()));
    _subs.add(player.loopModeStream.listen((_) => notifyListeners()));
    _subs.add(player.processingStateStream.listen((s) {
      if (s == ProcessingState.completed && sleepMode == SleepMode.endOfTrack) {
        cancelSleep();
      }
    }));

    // Pulihkan pengaturan EQ, shuffle, repeat.
    final loop = library.settings['loopMode'] as int? ?? 0;
    await player.setLoopMode(LoopMode.values[loop.clamp(0, 2)]);
    if (equalizer != null) {
      await equalizer!.setEnabled(library.settings['eqEnabled'] == true);
    }
  }

  // ------------------------------------------------------------------ queue

  Track? get currentTrack {
    final tag = player.sequenceState.currentSource?.tag;
    if (tag is MediaItem) return library.byId(tag.id);
    return null;
  }

  /// Antrean sesuai urutan pemutaran saat ini (memperhitungkan shuffle).
  List<Track> get queue => player.sequenceState.effectiveSequence
      .map((s) => s.tag)
      .whereType<MediaItem>()
      .map((m) => library.byId(m.id))
      .whereType<Track>()
      .toList();

  int get currentQueuePosition {
    final st = player.sequenceState;
    final idx = st.currentIndex;
    if (idx == null) return -1;
    if (!st.shuffleModeEnabled) return idx;
    return st.shuffleIndices.indexOf(idx);
  }

  AudioSource _source(Track t) => AudioSource.file(
        t.path,
        tag: MediaItem(
          id: t.id,
          title: t.title,
          artist: t.artist,
          album: t.album,
          duration: t.durationMs > 0 ? t.duration : null,
          artUri: t.artPath != null ? Uri.file(t.artPath!) : null,
        ),
      );

  /// Memutar daftar lagu mulai dari [index].
  Future<void> playTracks(List<Track> tracks, {int index = 0, bool shuffle = false}) async {
    if (tracks.isEmpty) return;
    try {
      await player.setShuffleModeEnabled(false);
      await player.setAudioSources(
        tracks.map(_source).toList(),
        initialIndex: index.clamp(0, tracks.length - 1),
        initialPosition: Duration.zero,
      );
      if (shuffle) {
        await player.shuffle();
        await player.setShuffleModeEnabled(true);
      }
      await _restoreEqGains();
      player.play();
    } catch (e) {
      debugPrint('Gagal memutar: $e');
    }
    notifyListeners();
  }

  Future<void> playNext(Track t) async {
    if (player.sequence.isEmpty) return playTracks([t]);
    final idx = (player.currentIndex ?? -1) + 1;
    await player.insertAudioSource(idx, _source(t));
    notifyListeners();
  }

  Future<void> addToQueue(Track t) async {
    if (player.sequence.isEmpty) return playTracks([t]);
    await player.addAudioSource(_source(t));
    notifyListeners();
  }

  /// Hapus dari antrean berdasarkan posisi pada urutan efektif.
  Future<void> removeFromQueue(int effectivePos) async {
    final st = player.sequenceState;
    final idx = st.shuffleModeEnabled ? st.shuffleIndices[effectivePos] : effectivePos;
    await player.removeAudioSourceAt(idx);
    notifyListeners();
  }

  Future<void> moveInQueue(int from, int to) async {
    if (player.shuffleModeEnabled) return; // urutan acak tidak bisa digeser manual
    await player.moveAudioSource(from, to);
    notifyListeners();
  }

  Future<void> jumpTo(int effectivePos) async {
    final st = player.sequenceState;
    final idx = st.shuffleModeEnabled ? st.shuffleIndices[effectivePos] : effectivePos;
    await player.seek(Duration.zero, index: idx);
    player.play();
  }

  // ------------------------------------------------------------------ controls

  void togglePlay() => player.playing ? player.pause() : player.play();

  Future<void> next() async {
    if (player.hasNext) {
      await player.seekToNext();
    } else if (player.loopMode == LoopMode.off && player.sequence.isNotEmpty) {
      await player.seek(Duration.zero, index: player.shuffleModeEnabled
          ? player.sequenceState.shuffleIndices.first
          : 0);
      await player.pause();
    }
  }

  Future<void> previous() async {
    if (player.position > const Duration(seconds: 3) || !player.hasPrevious) {
      await player.seek(Duration.zero);
    } else {
      await player.seekToPrevious();
    }
  }

  Future<void> toggleShuffle() async {
    final enable = !player.shuffleModeEnabled;
    if (enable) await player.shuffle();
    await player.setShuffleModeEnabled(enable);
  }

  Future<void> cycleRepeat() async {
    final next = switch (player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await player.setLoopMode(next);
    library.setSetting('loopMode', next.index);
  }

  // ------------------------------------------------------------------ sleep timer

  SleepMode sleepMode = SleepMode.off;
  DateTime? sleepAt;
  Timer? _sleepTimer;
  bool _endOfTrackArmed = false;

  Duration? get sleepRemaining =>
      sleepAt?.difference(DateTime.now());

  void setSleepTimer(Duration d) {
    cancelSleep(notify: false);
    sleepMode = SleepMode.timer;
    sleepAt = DateTime.now().add(d);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      final left = sleepRemaining;
      if (left == null) return;
      if (left <= Duration.zero) {
        await _fadeOutAndPause();
        cancelSleep();
      } else {
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void sleepAtEndOfTrack() {
    cancelSleep(notify: false);
    sleepMode = SleepMode.endOfTrack;
    _endOfTrackArmed = true;
    notifyListeners();
  }

  void cancelSleep({bool notify = true}) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepAt = null;
    sleepMode = SleepMode.off;
    _endOfTrackArmed = false;
    if (notify) notifyListeners();
  }

  Future<void> _fadeOutAndPause() async {
    final start = player.volume;
    for (var i = 10; i >= 0; i--) {
      await player.setVolume(start * i / 10);
      await Future.delayed(const Duration(milliseconds: 250));
    }
    await player.pause();
    await player.setVolume(start);
  }

  // ------------------------------------------------------------------ equalizer

  Future<void> setEqEnabled(bool v) async {
    await equalizer?.setEnabled(v);
    await library.setSetting('eqEnabled', v);
    notifyListeners();
  }

  Future<void> setBandGain(AndroidEqualizerBand band, double gain) async {
    await band.setGain(gain);
    final gains = Map<String, dynamic>.from(library.settings['eqGains'] ?? {});
    gains['${band.index}'] = gain;
    library.settings['eqGains'] = gains;
  }

  Future<void> saveEq() => library.save();

  Future<void> applyPreset(String name, AndroidEqualizerParameters params) async {
    final preset = eqPresets[name] ?? eqPresets['Datar']!;
    final n = params.bands.length;
    for (var i = 0; i < n; i++) {
      // Petakan preset 5 pita ke n pita perangkat.
      final pos = n == 1 ? 0.0 : i * (preset.length - 1) / (n - 1);
      final lo = pos.floor(), hi = pos.ceil();
      final g = preset[lo] + (preset[hi] - preset[lo]) * (pos - lo);
      await setBandGain(params.bands[i], g.clamp(params.minDecibels, params.maxDecibels).toDouble());
    }
    library.settings['eqPreset'] = name;
    await library.save();
    notifyListeners();
  }

  bool _gainsRestored = false;
  Future<void> _restoreEqGains() async {
    if (equalizer == null || _gainsRestored) return;
    final gains = Map<String, dynamic>.from(library.settings['eqGains'] ?? {});
    if (gains.isEmpty) return;
    _gainsRestored = true;
    // parameters baru tersedia setelah player aktif; jangan blok pemutaran.
    unawaited(equalizer!.parameters.then((p) async {
      for (final b in p.bands) {
        final g = gains['${b.index}'];
        if (g is num) await b.setGain(g.toDouble());
      }
    }));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _sleepTimer?.cancel();
    player.dispose();
    super.dispose();
  }
}
