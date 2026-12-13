import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/track.dart';

const audioExtensions = {'mp3', 'm4a', 'aac', 'flac', 'wav', 'ogg', 'opus', 'aiff', 'aif'};

String newId() {
  final r = Random();
  return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
      '${r.nextInt(1 << 32).toRadixString(36)}';
}

String _ext(String path) {
  final i = path.lastIndexOf('.');
  return i < 0 ? '' : path.substring(i + 1).toLowerCase();
}

String _baseName(String path) {
  final name = path.split(RegExp(r'[\\/]')).last;
  final i = name.lastIndexOf('.');
  return i <= 0 ? name : name.substring(0, i);
}

String _safeFileName(String name) =>
    name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_').trim();

/// Hasil pembacaan metadata (dikirim dari isolate).
class _Meta {
  final String? title, artist, album, lyrics;
  final int durationMs;
  final Uint8List? picture;
  final String? pictureMime;
  _Meta(this.title, this.artist, this.album, this.durationMs, this.picture,
      this.pictureMime, this.lyrics);
}

_Meta _readMetaSync(String path) {
  try {
    final m = readMetadata(File(path), getImage: true);
    Picture? pic;
    if (m.pictures.isNotEmpty) {
      pic = m.pictures.firstWhere(
        (p) => p.pictureType == PictureType.coverFront,
        orElse: () => m.pictures.first,
      );
    }
    String? clean(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
    return _Meta(
      clean(m.title),
      clean(m.artist) ?? clean(m.albumArtist),
      clean(m.album),
      m.duration?.inMilliseconds ?? 0,
      pic?.bytes,
      pic?.mimetype,
      clean(m.lyrics),
    );
  } catch (_) {
    return _Meta(null, null, null, 0, null, null, null);
  }
}

/// Perpustakaan musik offline: menyimpan daftar lagu, playlist, favorit,
/// riwayat, dan pengaturan dalam satu file JSON di penyimpanan aplikasi.
class LibraryService extends ChangeNotifier {
  late Directory _root;
  late Directory musicDir;
  late Directory coversDir;
  late Directory lyricsDir;
  late File _dbFile;

  final Map<String, Track> _tracks = {};
  final List<Playlist> playlists = [];
  final List<String> favorites = [];
  final List<String> recent = [];
  final Map<String, dynamic> settings = {};

  bool loaded = false;
  bool busy = false;
  String? busyLabel;

  List<Track> get tracks => _tracks.values.toList();
  Track? byId(String id) => _tracks[id];
  bool get isEmpty => _tracks.isEmpty;

  List<Track> resolve(Iterable<String> ids) =>
      ids.map((id) => _tracks[id]).whereType<Track>().toList();

  List<Track> get favoriteTracks => resolve(favorites);
  List<Track> get recentTracks => resolve(recent);

  List<Track> get recentlyAdded =>
      tracks..sort((a, b) => b.addedAt.compareTo(a.addedAt));

  List<Track> get mostPlayed => (tracks.where((t) => t.playCount > 0).toList()
    ..sort((a, b) => b.playCount.compareTo(a.playCount)));

  List<Track> sortedTracks() =>
      tracks..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

  Map<String, List<Track>> get byArtist {
    final m = <String, List<Track>>{};
    for (final t in tracks) {
      m.putIfAbsent(t.artist, () => []).add(t);
    }
    return Map.fromEntries(m.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase())));
  }

  Map<String, List<Track>> get byAlbum {
    final m = <String, List<Track>>{};
    for (final t in tracks) {
      m.putIfAbsent(t.album, () => []).add(t);
    }
    return Map.fromEntries(m.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase())));
  }

  bool isFavorite(String id) => favorites.contains(id);

  // ---------------------------------------------------------------- persist

  Future<void> init() async {
    _root = await getApplicationDocumentsDirectory();
    musicDir = Directory('${_root.path}/Music');
    coversDir = Directory('${_root.path}/.covers');
    lyricsDir = Directory('${_root.path}/.lyrics');
    for (final d in [musicDir, coversDir, lyricsDir]) {
      if (!await d.exists()) await d.create(recursive: true);
    }
    _dbFile = File('${_root.path}/library.json');
    if (await _dbFile.exists()) {
      try {
        final j = jsonDecode(await _dbFile.readAsString()) as Map<String, dynamic>;
        for (final t in (j['tracks'] as List? ?? [])) {
          final track = Track.fromJson(Map<String, dynamic>.from(t));
          _tracks[track.id] = track;
        }
        playlists.addAll((j['playlists'] as List? ?? [])
            .map((p) => Playlist.fromJson(Map<String, dynamic>.from(p))));
        favorites.addAll(List<String>.from(j['favorites'] ?? const []));
        recent.addAll(List<String>.from(j['recent'] ?? const []));
        settings.addAll(Map<String, dynamic>.from(j['settings'] ?? const {}));
      } catch (e) {
        debugPrint('Gagal membaca library.json: $e');
      }
    }
    loaded = true;
    notifyListeners();
    // Lagu yang ditaruh lewat app Files (iOS) / folder Music aplikasi.
    await rescan(silent: true);
  }

  Future<void> save() async {
    final data = {
      'tracks': _tracks.values.map((t) => t.toJson()).toList(),
      'playlists': playlists.map((p) => p.toJson()).toList(),
      'favorites': favorites,
      'recent': recent,
      'settings': settings,
    };
    final tmp = File('${_dbFile.path}.tmp');
    await tmp.writeAsString(jsonEncode(data));
    await tmp.rename(_dbFile.path);
  }

  void _setBusy(String? label) {
    busy = label != null;
    busyLabel = label;
    notifyListeners();
  }

  // ---------------------------------------------------------------- import

  /// Menyalin file audio ke folder Music aplikasi lalu mendaftarkannya.
  /// Mengembalikan jumlah lagu baru.
  Future<int> importFiles(List<String> paths, {String source = 'import'}) async {
    var added = 0;
    final lrcFiles = paths.where((p) => _ext(p) == 'lrc').toList();
    final audio = paths.where((p) => audioExtensions.contains(_ext(p))).toList();
    for (var i = 0; i < audio.length; i++) {
      _setBusy('Mengimpor ${i + 1}/${audio.length}…');
      final src = File(audio[i]);
      if (!await src.exists()) continue;
      final name = _safeFileName(src.uri.pathSegments.last);
      var dest = File('${musicDir.path}/$name');
      if (await dest.exists()) {
        if (await dest.length() == await src.length()) {
          // File yang sama sudah ada.
          if (_tracks.values.any((t) => t.path == dest.path)) continue;
        } else {
          dest = File('${musicDir.path}/${_baseName(name)}_${newId().substring(0, 4)}.${_ext(name)}');
        }
      }
      await src.copy(dest.path);
      final t = await _register(dest.path, source: source);
      if (t != null) added++;
    }
    for (final lrc in lrcFiles) {
      final base = _baseName(lrc).toLowerCase();
      final match = _tracks.values.where((t) =>
          _baseName(t.path).toLowerCase() == base ||
          t.title.toLowerCase() == base);
      if (match.isNotEmpty) await attachLyrics(match.first, lrc);
    }
    _setBusy(null);
    await save();
    return added;
  }

  /// Mendaftarkan file yang sudah berada di folder Music.
  Future<Track?> _register(String path,
      {String source = 'import', String? title, String? artist, String? album,
      String? license, Uint8List? coverBytes}) async {
    if (_tracks.values.any((t) => t.path == path)) return null;
    final meta = await Isolate.run(() => _readMetaSync(path));
    final id = newId();
    String? artPath;
    final pic = coverBytes ?? meta.picture;
    if (pic != null && pic.isNotEmpty) {
      final ext = (meta.pictureMime ?? '').contains('png') ? 'png' : 'jpg';
      final f = File('${coversDir.path}/$id.$ext');
      await f.writeAsBytes(pic);
      artPath = f.path;
    }
    String? lyricsPath;
    final sideLrc = File('${path.substring(0, path.lastIndexOf('.'))}.lrc');
    if (await sideLrc.exists()) {
      final f = File('${lyricsDir.path}/$id.lrc');
      await sideLrc.copy(f.path);
      lyricsPath = f.path;
    } else if (meta.lyrics != null) {
      final f = File('${lyricsDir.path}/$id.lrc');
      await f.writeAsString(meta.lyrics!);
      lyricsPath = f.path;
    }
    final t = Track(
      id: id,
      title: title ?? meta.title ?? _baseName(path),
      artist: artist ?? meta.artist ?? 'Artis tidak dikenal',
      album: album ?? meta.album ?? 'Album tidak dikenal',
      path: path,
      durationMs: meta.durationMs,
      artPath: artPath,
      lyricsPath: lyricsPath,
      source: source,
      license: license,
    );
    _tracks[id] = t;
    notifyListeners();
    return t;
  }

  /// Dipakai pengunduh Jamendo setelah file tersimpan.
  Future<Track?> registerDownloaded(String path,
      {required String title, required String artist, required String album,
      String? license, Uint8List? coverBytes, String source = 'jamendo'}) async {
    final t = await _register(path,
        source: source, title: title, artist: artist, album: album,
        license: license, coverBytes: coverBytes);
    await save();
    return t;
  }

  /// Memindai folder Music (serta file yang ditaruh langsung di folder root
  /// aplikasi lewat iTunes / Apple Devices File Sharing atau aplikasi File iOS):
  /// tambah file baru, hapus entri yang filenya hilang.
  Future<int> rescan({bool silent = false}) async {
    if (!silent) _setBusy('Memindai folder musik…');
    var added = 0;

    // Pindahkan file audio / .lrc yang ditaruh langsung di root Documents (iOS File Sharing) ke Music/.
    try {
      final rootEntries = await _root.list(recursive: false, followLinks: false).toList();
      for (final e in rootEntries) {
        if (e is! File) continue;
        final ext = _ext(e.path);
        if (!audioExtensions.contains(ext) && ext != 'lrc') continue;
        final name = _safeFileName(e.uri.pathSegments.last);
        var dest = File('${musicDir.path}/$name');
        if (await dest.exists()) {
          dest = File(
            '${musicDir.path}/${_baseName(name)}_${newId().substring(0, 4)}.$ext',
          );
        }
        try {
          await e.rename(dest.path);
        } catch (_) {
          await e.copy(dest.path);
          try {
            await e.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}

    final existing = <String>{};
    await for (final e in musicDir.list(recursive: true, followLinks: false)) {
      if (e is File && audioExtensions.contains(_ext(e.path))) {
        existing.add(e.path);
        if (!_tracks.values.any((t) => t.path == e.path)) {
          if (await _register(e.path) != null) added++;
        }
      }
    }
    // Pasangkan juga file .lrc baru di folder Music ke lagu yang belum punya lirik.
    await for (final e in musicDir.list(recursive: true, followLinks: false)) {
      if (e is File && _ext(e.path) == 'lrc') {
        final base = _baseName(e.path).toLowerCase();
        for (final t in _tracks.values) {
          if (t.lyricsPath == null &&
              (_baseName(t.path).toLowerCase() == base ||
                  t.title.toLowerCase() == base)) {
            await attachLyrics(t, e.path);
          }
        }
      }
    }
    final missing = _tracks.values.where((t) => !existing.contains(t.path)).toList();
    for (final t in missing) {
      _forget(t.id);
    }
    if (!silent || added > 0 || missing.isNotEmpty) await save();
    _setBusy(null);
    return added;
  }

  void _forget(String id) {
    final t = _tracks.remove(id);
    favorites.remove(id);
    recent.remove(id);
    for (final p in playlists) {
      p.trackIds.remove(id);
    }
    if (t?.artPath != null) File(t!.artPath!).delete().ignore();
    if (t?.lyricsPath != null) File(t!.lyricsPath!).delete().ignore();
  }

  Future<void> deleteTrack(Track t) async {
    try {
      await File(t.path).delete();
    } catch (_) {}
    _forget(t.id);
    notifyListeners();
    await save();
  }

  Future<void> updateInfo(Track t, {String? title, String? artist, String? album}) async {
    if (title != null && title.trim().isNotEmpty) t.title = title.trim();
    if (artist != null && artist.trim().isNotEmpty) t.artist = artist.trim();
    if (album != null && album.trim().isNotEmpty) t.album = album.trim();
    notifyListeners();
    await save();
  }

  // ---------------------------------------------------------------- lyrics

  Future<void> attachLyrics(Track t, String lrcPath) async {
    final f = File('${lyricsDir.path}/${t.id}.lrc');
    await File(lrcPath).copy(f.path);
    t.lyricsPath = f.path;
    notifyListeners();
    await save();
  }

  Future<void> removeLyrics(Track t) async {
    if (t.lyricsPath != null) {
      try {
        await File(t.lyricsPath!).delete();
      } catch (_) {}
    }
    t.lyricsPath = null;
    notifyListeners();
    await save();
  }

  Future<String?> readLyrics(Track t) async {
    if (t.lyricsPath == null) return null;
    final f = File(t.lyricsPath!);
    if (!await f.exists()) return null;
    try {
      return await f.readAsString();
    } catch (_) {
      return latin1.decode(await f.readAsBytes());
    }
  }

  // ---------------------------------------------------------------- favorites/recent

  Future<void> toggleFavorite(String id) async {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.insert(0, id);
    }
    notifyListeners();
    await save();
  }

  Future<void> markPlayed(String id) async {
    final t = _tracks[id];
    if (t == null) return;
    t.playCount++;
    t.lastPlayedAt = DateTime.now();
    recent
      ..remove(id)
      ..insert(0, id);
    if (recent.length > 50) recent.removeRange(50, recent.length);
    notifyListeners();
    await save();
  }

  // ---------------------------------------------------------------- playlists

  Future<Playlist> createPlaylist(String name, {List<String>? trackIds}) async {
    final p = Playlist(id: newId(), name: name.trim().isEmpty ? 'Playlist baru' : name.trim(),
        trackIds: trackIds);
    playlists.insert(0, p);
    notifyListeners();
    await save();
    return p;
  }

  Future<void> renamePlaylist(Playlist p, String name) async {
    if (name.trim().isEmpty) return;
    p.name = name.trim();
    notifyListeners();
    await save();
  }

  Future<void> deletePlaylist(Playlist p) async {
    playlists.remove(p);
    notifyListeners();
    await save();
  }

  Future<bool> addToPlaylist(Playlist p, String trackId) async {
    if (p.trackIds.contains(trackId)) return false;
    p.trackIds.add(trackId);
    notifyListeners();
    await save();
    return true;
  }

  Future<void> removeFromPlaylist(Playlist p, String trackId) async {
    p.trackIds.remove(trackId);
    notifyListeners();
    await save();
  }

  Future<void> reorderPlaylist(Playlist p, int oldIndex, int newIndex) async {
    final id = p.trackIds.removeAt(oldIndex);
    p.trackIds.insert(newIndex, id);
    notifyListeners();
    await save();
  }

  Playlist? playlistById(String id) {
    for (final p in playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  // ---------------------------------------------------------------- settings

  String get jamendoClientId => (settings['jamendoClientId'] ?? '') as String;

  Future<void> setSetting(String key, dynamic value) async {
    settings[key] = value;
    notifyListeners();
    await save();
  }

  // ---------------------------------------------------------------- search

  List<Track> search(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return [];
    return tracks
        .where((t) =>
            t.title.toLowerCase().contains(s) ||
            t.artist.toLowerCase().contains(s) ||
            t.album.toLowerCase().contains(s))
        .toList()
      ..sort((a, b) {
        final at = a.title.toLowerCase().startsWith(s) ? 0 : 1;
        final bt = b.title.toLowerCase().startsWith(s) ? 0 : 1;
        return at != bt ? at - bt : a.title.compareTo(b.title);
      });
  }
}
