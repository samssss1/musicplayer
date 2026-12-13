/// Satu lagu di perpustakaan lokal. Semua file berada di penyimpanan aplikasi,
/// jadi bisa diputar tanpa internet.
class Track {
  final String id;
  String title;
  String artist;
  String album;
  final String path;
  int durationMs;
  String? artPath;
  String? lyricsPath;

  /// Asal lagu: 'import', 'jamendo', 'fma', 'yt_audio_library', dll.
  String source;

  /// Info lisensi (mis. URL Creative Commons dari Jamendo).
  String? license;
  final DateTime addedAt;
  int playCount;
  DateTime? lastPlayedAt;

  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    this.durationMs = 0,
    this.artPath,
    this.lyricsPath,
    this.source = 'import',
    this.license,
    DateTime? addedAt,
    this.playCount = 0,
    this.lastPlayedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  Duration get duration => Duration(milliseconds: durationMs);

  factory Track.fromJson(Map<String, dynamic> j) => Track(
        id: j['id'] as String,
        title: (j['title'] ?? 'Tanpa judul') as String,
        artist: (j['artist'] ?? 'Artis tidak dikenal') as String,
        album: (j['album'] ?? 'Album tidak dikenal') as String,
        path: j['path'] as String,
        durationMs: (j['durationMs'] ?? 0) as int,
        artPath: j['artPath'] as String?,
        lyricsPath: j['lyricsPath'] as String?,
        source: (j['source'] ?? 'import') as String,
        license: j['license'] as String?,
        addedAt: DateTime.tryParse(j['addedAt'] ?? '') ?? DateTime.now(),
        playCount: (j['playCount'] ?? 0) as int,
        lastPlayedAt: DateTime.tryParse(j['lastPlayedAt'] ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'path': path,
        'durationMs': durationMs,
        'artPath': artPath,
        'lyricsPath': lyricsPath,
        'source': source,
        'license': license,
        'addedAt': addedAt.toIso8601String(),
        'playCount': playCount,
        'lastPlayedAt': lastPlayedAt?.toIso8601String(),
      };
}

class Playlist {
  final String id;
  String name;
  final List<String> trackIds;
  final DateTime createdAt;

  Playlist({
    required this.id,
    required this.name,
    List<String>? trackIds,
    DateTime? createdAt,
  })  : trackIds = trackIds ?? [],
        createdAt = createdAt ?? DateTime.now();

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        id: j['id'] as String,
        name: j['name'] as String,
        trackIds: List<String>.from(j['trackIds'] ?? const []),
        createdAt: DateTime.tryParse(j['createdAt'] ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'trackIds': trackIds,
        'createdAt': createdAt.toIso8601String(),
      };
}
