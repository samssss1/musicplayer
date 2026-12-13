import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/import_helper.dart';
import '../widgets/track_actions.dart';
import '../widgets/track_tile.dart';
import 'collection_detail_screen.dart';

enum _LibTab { all, playlists, songs, artists, albums }

enum _SongSort { title, newest, mostPlayed, artist }

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  _LibTab _tab = _LibTab.all;
  _SongSort _sort = _SongSort.title;

  List<Track> _sortedSongs(LibraryService lib) {
    final list = lib.tracks;
    switch (_sort) {
      case _SongSort.title:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case _SongSort.newest:
        list.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      case _SongSort.mostPlayed:
        list.sort((a, b) => b.playCount.compareTo(a.playCount));
      case _SongSort.artist:
        list.sort((a, b) {
          final c = a.artist.toLowerCase().compareTo(b.artist.toLowerCase());
          return c != 0 ? c : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
    }
    return list;
  }

  String _sortLabel(_SongSort s) => switch (s) {
        _SongSort.title => 'Judul (A–Z)',
        _SongSort.newest => 'Terbaru ditambahkan',
        _SongSort.mostPlayed => 'Paling sering diputar',
        _SongSort.artist => 'Nama artis',
      };

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryService>();
    final player = context.watch<PlayerService>();

    final tabs = [
      (_LibTab.all, 'Semua'),
      (_LibTab.playlists, 'Playlist'),
      (_LibTab.songs, 'Lagu (${lib.tracks.length})'),
      (_LibTab.artists, 'Artis'),
      (_LibTab.albums, 'Album'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Koleksi Kamu'),
        actions: [
          IconButton(
            tooltip: 'Buat playlist baru',
            icon: const Icon(Icons.playlist_add_rounded),
            onPressed: () => showCreatePlaylistDialog(context),
          ),
          IconButton(
            tooltip: 'Impor lagu / LRC',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => pickAndImportMusic(context),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final item = tabs[i];
                final selected = _tab == item.$1;
                return ChoiceChip(
                  label: Text(item.$2),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _tab = item.$1),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: switch (_tab) {
              _LibTab.all => _buildOverview(context, lib, player),
              _LibTab.playlists => _buildPlaylists(context, lib),
              _LibTab.songs => _buildSongs(context, lib, player),
              _LibTab.artists => _buildGroupList(
                  context,
                  groups: lib.byArtist,
                  subtitleLabel: 'Artis',
                  icon: Icons.person_rounded,
                  isArtist: true,
                ),
              _LibTab.albums => _buildGroupList(
                  context,
                  groups: lib.byAlbum,
                  subtitleLabel: 'Album',
                  icon: Icons.album_rounded,
                  isArtist: false,
                ),
            },
          ),
        ],
      ),
    );
  }

  Widget _favoritesTile(BuildContext context, LibraryService lib) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: const CoverArt(
        seed: 'favorites',
        size: 52,
        radius: 8,
        fallbackIcon: Icons.favorite_rounded,
        customGradient: [Color(0xFF450AF5), Color(0xFF8E8EE5)],
      ),
      title: const Text(
        'Lagu yang Disukai',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        'Playlist disematkan • ${lib.favorites.length} lagu',
        style: const TextStyle(color: SpotifyColors.textSecondary, fontSize: 12.5),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TrackCollectionScreen(
            title: 'Lagu yang Disukai',
            subtitle: 'Koleksi Favorit',
            seed: 'favorites',
            icon: Icons.favorite_rounded,
            gradient: const [Color(0xFF450AF5), Color(0xFF8E8EE5)],
            selector: (l) => l.favoriteTracks,
          ),
        ),
      ),
    );
  }

  Widget _playlistTile(BuildContext context, LibraryService lib, Playlist pl) {
    final resolved = lib.resolve(pl.trackIds);
    final firstArt = resolved.where((t) => t.artPath != null).firstOrNull?.artPath;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CoverArt(
        artPath: firstArt,
        seed: pl.name,
        size: 52,
        radius: 8,
        fallbackIcon: Icons.queue_music_rounded,
      ),
      title: Text(
        pl.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        'Playlist • ${resolved.length} lagu',
        style: const TextStyle(color: SpotifyColors.textSecondary, fontSize: 12.5),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PlaylistDetailScreen(playlistId: pl.id),
        ),
      ),
    );
  }

  Widget _buildOverview(
    BuildContext context,
    LibraryService lib,
    PlayerService player,
  ) {
    final songs = _sortedSongs(lib);
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        _favoritesTile(context, lib),
        ...lib.playlists.map((pl) => _playlistTile(context, lib, pl)),
        if (songs.isEmpty)
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Text(
                  'Belum ada lagu di koleksi offline.',
                  style: TextStyle(color: SpotifyColors.textSecondary),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => pickAndImportMusic(context),
                  icon: const Icon(Icons.folder_open_rounded),
                  label: const Text('Impor Lagu dari Perangkat'),
                ),
              ],
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Text(
                  'Semua Lagu (${songs.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => player.playTracks(songs, shuffle: true),
                  icon: const Icon(Icons.shuffle_rounded, size: 18),
                  label: const Text('Putar Acak'),
                ),
              ],
            ),
          ),
          ...List.generate(
            songs.length,
            (i) => TrackTile(
              track: songs[i],
              contextQueue: songs,
              index: i,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlaylists(BuildContext context, LibraryService lib) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        _favoritesTile(context, lib),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: SpotifyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.add_rounded, color: SpotifyColors.green),
          ),
          title: const Text(
            'Buat playlist baru',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          onTap: () => showCreatePlaylistDialog(context),
        ),
        ...lib.playlists.map((pl) => _playlistTile(context, lib, pl)),
      ],
    );
  }

  Widget _buildSongs(
    BuildContext context,
    LibraryService lib,
    PlayerService player,
  ) {
    final songs = _sortedSongs(lib);
    if (songs.isEmpty) {
      return Center(
        child: FilledButton.icon(
          onPressed: () => pickAndImportMusic(context),
          icon: const Icon(Icons.library_add_rounded),
          label: const Text('Impor Lagu'),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              PopupMenuButton<_SongSort>(
                initialValue: _sort,
                onSelected: (v) => setState(() => _sort = v),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sort_rounded,
                      size: 18,
                      color: SpotifyColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _sortLabel(_sort),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: SpotifyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                itemBuilder: (_) => _SongSort.values
                    .map(
                      (s) => PopupMenuItem(
                        value: s,
                        child: Text(_sortLabel(s)),
                      ),
                    )
                    .toList(),
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: () => player.playTracks(songs, shuffle: true),
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: const Text('Acak'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 120),
            itemCount: songs.length,
            itemBuilder: (_, i) => TrackTile(
              track: songs[i],
              contextQueue: songs,
              index: i,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupList(
    BuildContext context, {
    required Map<String, List<Track>> groups,
    required String subtitleLabel,
    required IconData icon,
    required bool isArtist,
  }) {
    if (groups.isEmpty) {
      return Center(
        child: Text(
          'Belum ada ${subtitleLabel.toLowerCase()} di koleksi.',
          style: const TextStyle(color: SpotifyColors.textSecondary),
        ),
      );
    }

    final entries = groups.entries.toList();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 120),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final name = entries[i].key;
        final list = entries[i].value;
        final firstArt = list.where((t) => t.artPath != null).firstOrNull?.artPath;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: CoverArt(
            artPath: firstArt,
            seed: name,
            size: 52,
            radius: isArtist ? 26 : 8,
            fallbackIcon: icon,
          ),
          title: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '$subtitleLabel • ${list.length} lagu',
            style: const TextStyle(
              color: SpotifyColors.textSecondary,
              fontSize: 12.5,
            ),
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TrackCollectionScreen(
                title: name,
                subtitle: subtitleLabel,
                seed: name,
                icon: icon,
                selector: (l) => (isArtist ? l.byArtist[name] : l.byAlbum[name]) ?? const [],
              ),
            ),
          ),
        );
      },
    );
  }
}
