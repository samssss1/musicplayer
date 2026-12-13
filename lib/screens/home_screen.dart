import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/import_helper.dart';
import '../widgets/track_tile.dart';
import 'collection_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onGoToDiscover;
  final VoidCallback onGoToLibrary;
  final VoidCallback onOpenSettings;

  const HomeScreen({
    super.key,
    required this.onGoToDiscover,
    required this.onGoToLibrary,
    required this.onOpenSettings,
  });

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _openCollection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String seed,
    required IconData icon,
    List<Color>? gradient,
    required List<Track> Function(LibraryService) selector,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrackCollectionScreen(
          title: title,
          subtitle: subtitle,
          seed: seed,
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
    final player = context.watch<PlayerService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_greeting()),
        actions: [
          IconButton(
            tooltip: 'Impor file musik / LRC',
            icon: const Icon(Icons.library_add_rounded),
            onPressed: () => pickAndImportMusic(context),
          ),
          IconButton(
            tooltip: 'Pindai ulang folder musik',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              final added = await lib.rescan();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      added > 0
                          ? 'Ditemukan $added lagu baru.'
                          : 'Folder musik sudah mutakhir (${lib.tracks.length} lagu).',
                    ),
                  ),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Pengaturan & Alat Audio',
            icon: const Icon(Icons.tune_rounded),
            onPressed: onOpenSettings,
          ),
        ],
      ),
      body: !lib.loaded
          ? const Center(child: CircularProgressIndicator())
          : lib.isEmpty
              ? _EmptyLibraryOnboarding(
                  musicFolderPath: lib.musicDir.path,
                  onImport: () => pickAndImportMusic(context),
                  onDiscover: onGoToDiscover,
                )
              : _PopulatedHome(
                  lib: lib,
                  player: player,
                  onGoToLibrary: onGoToLibrary,
                  onOpenCollection: (title, sub, seed, icon, grad, sel) =>
                      _openCollection(
                    context,
                    title: title,
                    subtitle: sub,
                    seed: seed,
                    icon: icon,
                    gradient: grad,
                    selector: sel,
                  ),
                ),
    );
  }
}

class _EmptyLibraryOnboarding extends StatelessWidget {
  final String musicFolderPath;
  final VoidCallback onImport;
  final VoidCallback onDiscover;

  const _EmptyLibraryOnboarding({
    required this.musicFolderPath,
    required this.onImport,
    required this.onDiscover,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1DB954), Color(0xFF0E3B20), Color(0xFF181818)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.headphones_rounded,
                  size: 34,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Koleksi Musik Offline Pribadimu',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Putar lagu tanpa kuota & tanpa iklan. Mendukung MP3, FLAC, M4A, WAV, OGG, OPUS, lirik sinkron (.lrc), equalizer, dan sleep timer.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.white70,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                    onPressed: onImport,
                    icon: const Icon(Icons.folder_open_rounded),
                    label: const Text(
                      'Impor Lagu / LRC',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onPressed: onDiscover,
                    icon: const Icon(Icons.explore_outlined),
                    label: const Text('Musik Gratis Legal'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.snippet_folder_outlined,
                  color: SpotifyColors.green,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Folder Musik Aplikasi',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        musicFolderPath,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SpotifyColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Kamu juga bisa menaruh file audio & .lrc dengan nama yang sama langsung ke folder ini lalu ketuk tombol Pindai Ulang.',
                        style: TextStyle(
                          fontSize: 12,
                          color: SpotifyColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PopulatedHome extends StatelessWidget {
  final LibraryService lib;
  final PlayerService player;
  final VoidCallback onGoToLibrary;
  final void Function(
    String title,
    String subtitle,
    String seed,
    IconData icon,
    List<Color>? gradient,
    List<Track> Function(LibraryService) selector,
  ) onOpenCollection;

  const _PopulatedHome({
    required this.lib,
    required this.player,
    required this.onGoToLibrary,
    required this.onOpenCollection,
  });

  @override
  Widget build(BuildContext context) {
    final added = lib.recentlyAdded.take(10).toList();
    final top = lib.mostPlayed.take(8).toList();
    final recent = lib.recentTracks.take(8).toList();
    final allSorted = lib.sortedTracks();

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        // Grid pintasan cepat ala Spotify
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _QuickCard(
                title: 'Lagu Disukai',
                subtitle: '${lib.favorites.length} lagu',
                icon: Icons.favorite_rounded,
                gradient: const [Color(0xFF450AF5), Color(0xFF8E8EE5)],
                onTap: () => onOpenCollection(
                  'Lagu yang Disukai',
                  'Koleksi Favorit',
                  'favorites',
                  Icons.favorite_rounded,
                  const [Color(0xFF450AF5), Color(0xFF8E8EE5)],
                  (l) => l.favoriteTracks,
                ),
              ),
              _QuickCard(
                title: 'Putar Acak',
                subtitle: '${allSorted.length} lagu',
                icon: Icons.shuffle_rounded,
                gradient: const [Color(0xFF1DB954), Color(0xFF0B5E28)],
                onTap: () => player.playTracks(allSorted, shuffle: true),
              ),
              _QuickCard(
                title: 'Baru Diputar',
                subtitle: '${lib.recent.length} riwayat',
                icon: Icons.history_rounded,
                gradient: const [Color(0xFF00B4DB), Color(0xFF00527A)],
                onTap: () => onOpenCollection(
                  'Baru Diputar',
                  'Riwayat Pemutaran',
                  'recent',
                  Icons.history_rounded,
                  const [Color(0xFF00B4DB), Color(0xFF00527A)],
                  (l) => l.recentTracks,
                ),
              ),
              _QuickCard(
                title: 'Sering Diputar',
                subtitle: 'Top favoritmu',
                icon: Icons.trending_up_rounded,
                gradient: const [Color(0xFFF7971E), Color(0xFF8A3B00)],
                onTap: () => onOpenCollection(
                  'Paling Sering Diputar',
                  'Statistik Offline',
                  'most_played',
                  Icons.trending_up_rounded,
                  const [Color(0xFFF7971E), Color(0xFF8A3B00)],
                  (l) => l.mostPlayed,
                ),
              ),
            ],
          ),
        ),

        if (recent.isNotEmpty) ...[
          _SectionHeader(
            title: 'Lanjutkan Mendengarkan',
            actionLabel: 'Semua',
            onAction: () => onOpenCollection(
              'Baru Diputar',
              'Riwayat Pemutaran',
              'recent',
              Icons.history_rounded,
              null,
              (l) => l.recentTracks,
            ),
          ),
          _HorizontalTrackCards(tracks: recent),
        ],

        _SectionHeader(
          title: 'Baru Ditambahkan',
          actionLabel: 'Koleksi',
          onAction: onGoToLibrary,
        ),
        _HorizontalTrackCards(tracks: added),

        if (top.isNotEmpty) ...[
          _SectionHeader(
            title: 'Paling Sering Diputar',
            actionLabel: 'Lihat',
            onAction: () => onOpenCollection(
              'Paling Sering Diputar',
              'Statistik Offline',
              'most_played',
              Icons.trending_up_rounded,
              null,
              (l) => l.mostPlayed,
            ),
          ),
          ...List.generate(
            top.take(5).length,
            (i) => TrackTile(
              track: top[i],
              contextQueue: top,
              index: i,
            ),
          ),
        ],

        _SectionHeader(
          title: 'Semua Lagu (${allSorted.length})',
          actionLabel: 'Buka Koleksi',
          onAction: onGoToLibrary,
        ),
        ...List.generate(
          allSorted.take(10).length,
          (i) => TrackTile(
            track: allSorted[i],
            contextQueue: allSorted,
            index: i,
          ),
        ),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _QuickCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpotifyColors.surfaceElevated,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 54,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SpotifyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: SpotifyColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HorizontalTrackCards extends StatelessWidget {
  final List<Track> tracks;

  const _HorizontalTrackCards({required this.tracks});

  @override
  Widget build(BuildContext context) {
    final player = context.read<PlayerService>();
    return SizedBox(
      height: 186,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: tracks.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final t = tracks[i];
          return GestureDetector(
            onTap: () => player.playTracks(tracks, index: i),
            child: SizedBox(
              width: 132,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CoverArt(
                    artPath: t.artPath,
                    seed: '${t.artist}-${t.album}',
                    size: 132,
                    radius: 10,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: SpotifyColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
