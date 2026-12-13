import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/track.dart';
import 'library_service.dart';

class JamendoTrack {
  final String id;
  final String name;
  final String artistName;
  final String albumName;
  final int durationSec;
  final String audioUrl;
  final String downloadUrl;
  final bool downloadAllowed;
  final String imageUrl;
  final String licenseUrl;
  final String shareUrl;

  const JamendoTrack({
    required this.id,
    required this.name,
    required this.artistName,
    required this.albumName,
    required this.durationSec,
    required this.audioUrl,
    required this.downloadUrl,
    required this.downloadAllowed,
    required this.imageUrl,
    required this.licenseUrl,
    required this.shareUrl,
  });

  Duration get duration => Duration(seconds: durationSec);

  factory JamendoTrack.fromJson(Map<String, dynamic> j) => JamendoTrack(
        id: '${j['id'] ?? ''}',
        name: (j['name'] ?? 'Tanpa judul').toString(),
        artistName: (j['artist_name'] ?? 'Artis independen').toString(),
        albumName: (j['album_name'] ?? 'Single').toString(),
        durationSec: (j['duration'] is num) ? (j['duration'] as num).toInt() : 0,
        audioUrl: (j['audio'] ?? '').toString(),
        downloadUrl: (j['audiodownload'] ?? '').toString(),
        downloadAllowed: j['audiodownload_allowed'] != false,
        imageUrl: (j['album_image'] ?? j['image'] ?? '').toString(),
        licenseUrl: (j['license_ccurl'] ?? '').toString(),
        shareUrl: (j['shareurl'] ?? '').toString(),
      );
}

class FreeMusicPortal {
  final String name;
  final String subtitle;
  final String url;
  final String badge;

  const FreeMusicPortal({
    required this.name,
    required this.subtitle,
    required this.url,
    required this.badge,
  });
}

const freeMusicPortals = <FreeMusicPortal>[
  FreeMusicPortal(
    name: 'Free Music Archive (FMA)',
    subtitle: 'Ribuan lagu indie & instrumental berlisensi Creative Commons.',
    url: 'https://freemusicarchive.org/',
    badge: 'CC / Indie',
  ),
  FreeMusicPortal(
    name: 'YouTube Audio Library',
    subtitle: 'Koleksi musik & efek suara bebas royalti resmi dari YouTube.',
    url: 'https://studio.youtube.com/channel/UC/music',
    badge: 'Bebas Royalti',
  ),
  FreeMusicPortal(
    name: 'Pixabay Music',
    subtitle: 'Unduh MP3 gratis berbagai genre untuk didengar secara offline.',
    url: 'https://pixabay.com/music/',
    badge: 'MP3 Gratis',
  ),
  FreeMusicPortal(
    name: 'Musopen',
    subtitle: 'Rekaman musik klasik domain publik tanpa hak cipta.',
    url: 'https://musopen.org/music/',
    badge: 'Domain Publik',
  ),
  FreeMusicPortal(
    name: 'Internet Archive Audio',
    subtitle: 'Arsip jutaan rekaman konser, podcast, dan musik legal.',
    url: 'https://archive.org/details/audio',
    badge: 'Arsip Terbuka',
  ),
];

const jamendoGenres = <String>[
  '',
  'pop',
  'rock',
  'electronic',
  'chillout',
  'lofi',
  'jazz',
  'acoustic',
  'classical',
  'ambient',
  'hiphop',
];

/// Layanan penjelajah & pengunduh musik Creative Commons dari Jamendo.
/// Hanya memakai internet saat mencari/mengunduh; lagu tersimpan 100% offline.
class JamendoService extends ChangeNotifier {
  final LibraryService library;
  final http.Client _client;

  List<JamendoTrack> results = [];
  bool loading = false;
  String? error;
  String activeTag = '';
  String lastQuery = '';

  /// Progres unduhan per ID lagu Jamendo (0.0 .. 1.0, atau -1 bila ukuran tak diketahui).
  final Map<String, double> downloading = {};
  final Set<String> downloadedIds = {};

  JamendoService(this.library, {http.Client? client})
      : _client = client ?? http.Client();

  bool get hasClientId => library.jamendoClientId.trim().isNotEmpty;

  bool isAlreadyInLibrary(JamendoTrack jt) {
    if (downloadedIds.contains(jt.id)) return true;
    return library.tracks.any((t) =>
        t.source == 'jamendo' &&
        t.title.toLowerCase() == jt.name.toLowerCase() &&
        t.artist.toLowerCase() == jt.artistName.toLowerCase());
  }

  Future<void> search({String query = '', String? tag}) async {
    final cid = library.jamendoClientId.trim();
    lastQuery = query;
    if (tag != null) activeTag = tag;
    if (cid.isEmpty) {
      results = [];
      error = null;
      notifyListeners();
      return;
    }

    loading = true;
    error = null;
    notifyListeners();

    try {
      final params = <String, String>{
        'client_id': cid,
        'format': 'json',
        'limit': '30',
        'audioformat': 'mp32',
        'include': 'licenses',
        'order': query.trim().isEmpty ? 'popularity_week' : 'relevance',
      };
      if (query.trim().isNotEmpty) {
        params['search'] = query.trim();
      }
      if (activeTag.isNotEmpty) {
        params['fuzzytags'] = activeTag;
      }

      final uri = Uri.https('api.jamendo.com', '/v3.0/tracks/', params);
      final resp = await _client.get(uri).timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) {
        throw HttpException('Server mengembalikan kode ${resp.statusCode}');
      }

      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      final headers = body['headers'] as Map<String, dynamic>? ?? const {};
      if (headers['status'] != 'success') {
        final msg = (headers['error_message'] ?? 'Permintaan ditolak oleh Jamendo').toString();
        throw Exception(msg);
      }

      final list = (body['results'] as List? ?? const []);
      results = list
          .map((e) => JamendoTrack.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((t) => t.downloadUrl.isNotEmpty || t.audioUrl.isNotEmpty)
          .toList();
    } catch (e) {
      error = 'Gagal memuat katalog Jamendo: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  String _safeName(String s) =>
      s.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_').trim();

  Future<Track?> download(JamendoTrack jt) async {
    if (downloading.containsKey(jt.id)) return null;
    final url = (jt.downloadAllowed && jt.downloadUrl.isNotEmpty)
        ? jt.downloadUrl
        : jt.audioUrl;
    if (url.isEmpty) {
      throw Exception('URL unduhan tidak tersedia untuk lagu ini.');
    }

    downloading[jt.id] = 0.0;
    notifyListeners();

    File? partFile;
    try {
      final req = http.Request('GET', Uri.parse(url));
      final streamed = await _client.send(req).timeout(const Duration(seconds: 30));
      if (streamed.statusCode != 200) {
        throw HttpException('Gagal mengunduh (HTTP ${streamed.statusCode})');
      }

      final base = _safeName('${jt.artistName} - ${jt.name}');
      final finalPath = '${library.musicDir.path}/${base}_${jt.id}.mp3';
      partFile = File('$finalPath.part');
      final sink = partFile.openWrite();

      final total = streamed.contentLength ?? 0;
      var received = 0;
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        received += chunk.length;
        downloading[jt.id] = total > 0 ? (received / total).clamp(0.0, 1.0) : -1;
        notifyListeners();
      }
      await sink.flush();
      await sink.close();
      final saved = await partFile.rename(finalPath);
      partFile = null;

      Uint8List? coverBytes;
      if (jt.imageUrl.isNotEmpty) {
        try {
          final imgResp = await _client
              .get(Uri.parse(jt.imageUrl))
              .timeout(const Duration(seconds: 10));
          if (imgResp.statusCode == 200 && imgResp.bodyBytes.isNotEmpty) {
            coverBytes = imgResp.bodyBytes;
          }
        } catch (_) {}
      }

      final track = await library.registerDownloaded(
        saved.path,
        title: jt.name,
        artist: jt.artistName,
        album: jt.albumName,
        license: jt.licenseUrl.isNotEmpty ? jt.licenseUrl : jt.shareUrl,
        coverBytes: coverBytes,
        source: 'jamendo',
      );
      if (track != null && track.durationMs == 0 && jt.durationSec > 0) {
        track.durationMs = jt.durationSec * 1000;
        await library.save();
      }
      downloadedIds.add(jt.id);
      return track;
    } finally {
      if (partFile != null) {
        try {
          if (await partFile.exists()) await partFile.delete();
        } catch (_) {}
      }
      downloading.remove(jt.id);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}
