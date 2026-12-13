import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../services/library_service.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/track_tile.dart';
import 'collection_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _openCategory(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required IconData icon,
    required List<Track> Function(LibraryService) selector,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrackCollectionScreen(
          title: title,
          subtitle: subtitle,
          seed: title,
          icon: icon,
          gradient: gradient,
          selector: selector,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryService>();
    final q = _query.trim();
    final matchedTracks = q.isEmpty ? const <Track>[] : lib.search(q);
    final matchedPlaylists = q.isEmpty
        ? const <Playlist>[]
        : lib.playlists
            .where((p) => p.name.toLowerCase().contains(q.toLowerCase()))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Cari')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _ctrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Judul lagu, artis, album, atau playlist…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _ctrl.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: q.isEmpty
                ? _BrowseCategoriesGrid(
                    lib: lib,
                    onSelect: (title, sub, grad, icon, sel) => _openCategory(
                      context,
                      title: title,
                      subtitle: sub,
                      gradient: grad,
                      icon: icon,
                      selector: sel,
                    ),
                  )
                : (matchedTracks.isEmpty && matchedPlaylists.isEmpty)
                    ? Center(
                        child: Text(
                          'Tidak ada hasil untuk "$q".',
                          style: const TextStyle(
                            color: SpotifyColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 120),
                        children: [
                          if (matchedPlaylists.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 6, 16, 6),
                              child: Text(
                                'Playlist',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            ...matchedPlaylists.map(
                              (pl) => ListTile(
                                leading: CoverArt(
                                  seed: pl.name,
                                  size: 46,
                                  radius: 6,
                                  fallbackIcon: Icons.queue_music_rounded,
                                ),
                                title: Text(pl.name),
                                subtitle: Text('${pl.trackIds.length} lagu'),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PlaylistDetailScreen(
                                      playlistId: pl.id,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          if (matchedTracks.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                              child: Text(
                                'Lagu (${matchedTracks.length})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            ...List.generate(
                              matchedTracks.length,
                              (i) => TrackTile(
                                track: matchedTracks[i],
                                contextQueue: matchedTracks,
                                index: i,
                              ),
                            ),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _BrowseCategoriesGrid extends StatelessWidget {
  final LibraryService lib;
  final void Function(
    String title,
    String subtitle,
    List<Color> gradient,
    IconData icon,
    List<Track> Function(LibraryService) selector,
  ) onSelect;

  const _BrowseCategoriesGrid({
    required this.lib,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final withLyricsCount =
        lib.tracks.where((t) => t.lyricsPath != null).length;
    final jamendoCount =
        lib.tracks.where((t) => t.source == 'jamendo').length;

    final cards = [
      (
        'Lagu Disukai',
        '${lib.favorites.length} lagu',
        const [Color(0xFF450AF5), Color(0xFF8E2DE2)],
        Icons.favorite_rounded,
        (LibraryService l) => l.favoriteTracks,
      ),
      (
        'Dengan Lirik (.lrc)',
        '$withLyricsCount lagu',
        const [Color(0xFF1DB954), Color(0xFF0E5A2A)],
        Icons.lyrics_rounded,
        (LibraryService l) =>
            l.tracks.where((t) => t.lyricsPath != null).toList(),
      ),
      (
        'Baru Ditambahkan',
        '${lib.tracks.length} lagu',
        const [Color(0xFFE91429), Color(0xFF7B0A16)],
        Icons.fiber_new_rounded,
        (LibraryService l) => l.recentlyAdded,
      ),
      (
        'Sering Diputar',
        '${lib.mostPlayed.length} lagu',
        const [Color(0xFFF7971E), Color(0xFF934400)],
        Icons.local_fire_department_rounded,
        (LibraryService l) => l.mostPlayed,
      ),
      (
        'Unduhan Jamendo',
        '$jamendoCount lagu CC',
        const [Color(0xFF00B4DB), Color(0xFF00527A)],
        Icons.cloud_done_rounded,
        (LibraryService l) =>
            l.tracks.where((t) => t.source == 'jamendo').toList(),
      ),
      (
        'Baru Diputar',
        '${lib.recent.length} lagu',
        const [Color(0xFFEC008C), Color(0xFF6E0B45)],
        Icons.history_rounded,
        (LibraryService l) => l.recentTracks,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'Jelajahi Koleksi Offline',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.65,
          ),
          itemBuilder: (_, i) {
            final c = cards[i];
            return Material(
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelect(c.$1, c.$2, c.$3, c.$4, c.$5),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: c.$3,
                    ),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.$1,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c.$2,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Icon(
                          c.$4,
                          size: 38,
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
