import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/track_tile.dart';

/// Layar detail daftar lagu (Lagu Disukai, Artis, Album, atau Kategori).
class TrackCollectionScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String seed;
  final IconData icon;
  final List<Color>? gradient;
  final List<Track> Function(LibraryService lib) selector;

  const TrackCollectionScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.seed,
    required this.selector,
    this.icon = Icons.music_note_rounded,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryService>();
    final player = context.watch<PlayerService>();
    final tracks = selector(lib);
    final firstArt = tracks.where((t) => t.artPath != null).firstOrNull?.artPath;
    final colors = gradient ?? SpotifyColors.gradientFor(seed);
    final totalMs = tracks.fold<int>(0, (sum, t) => sum + t.durationMs);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: Color.lerp(SpotifyColors.bg, colors.first, 0.25),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.first.withValues(alpha: 0.75),
                      SpotifyColors.bg,
                    ],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 76, 20, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CoverArt(
                      artPath: firstArt,
                      seed: seed,
                      size: 124,
                      radius: 10,
                      fallbackIcon: icon,
                      customGradient: gradient,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subtitle.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w700,
                              color: SpotifyColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            totalMs > 0
                                ? '${tracks.length} lagu • ${formatDuration(Duration(milliseconds: totalMs))}'
                                : '${tracks.length} lagu',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: SpotifyColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (tracks.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          player.playTracks(tracks, shuffle: true),
                      icon: const Icon(Icons.shuffle_rounded, size: 19),
                      label: const Text('Acak'),
                    ),
                    const Spacer(),
                    FloatingActionButton(
                      heroTag: 'play_col_$title',
                      backgroundColor: SpotifyColors.green,
                      foregroundColor: Colors.black,
                      onPressed: () => player.playTracks(tracks),
                      child: const Icon(Icons.play_arrow_rounded, size: 32),
                    ),
                  ],
                ),
              ),
            ),
          if (tracks.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Belum ada lagu di daftar ini.',
                    style: TextStyle(color: SpotifyColors.textSecondary),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 110),
              sliver: SliverList.builder(
                itemCount: tracks.length,
                itemBuilder: (_, i) => TrackTile(
                  track: tracks[i],
                  contextQueue: tracks,
                  index: i,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Layar detail Playlist buatan pengguna (mendukung tambah, urut ulang, ganti nama, hapus).
class PlaylistDetailScreen extends StatefulWidget {
  final String playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  bool _reordering = false;

  Future<void> _showAddTracksPicker(BuildContext context, Playlist pl) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final lib = ctx.watch<LibraryService>();
        final all = lib.sortedTracks();
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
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
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tambah lagu ke "${pl.name}"',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Selesai'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: all.isEmpty
                    ? const Center(
                        child: Text(
                          'Koleksi lagu masih kosong.',
                          style: TextStyle(color: SpotifyColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollCtrl,
                        itemCount: all.length,
                        itemBuilder: (_, i) {
                          final t = all[i];
                          final inPl = pl.trackIds.contains(t.id);
                          return ListTile(
                            leading: CoverArt(
                              artPath: t.artPath,
                              seed: t.title,
                              size: 44,
                              radius: 6,
                            ),
                            title: Text(
                              t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              t.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                inPl
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: inPl
                                    ? SpotifyColors.green
                                    : SpotifyColors.textSecondary,
                              ),
                              onPressed: () {
                                if (inPl) {
                                  lib.removeFromPlaylist(pl, t.id);
                                } else {
                                  lib.addToPlaylist(pl, t.id);
                                }
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _rename(BuildContext context, Playlist pl) async {
    final ctrl = TextEditingController(text: pl.name);
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti Nama Playlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nama playlist'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (next != null && context.mounted) {
      await context.read<LibraryService>().renamePlaylist(pl, next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryService>();
    final player = context.watch<PlayerService>();
    final pl = lib.playlistById(widget.playlistId);
    if (pl == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Playlist tidak ditemukan.')),
      );
    }

    final tracks = lib.resolve(pl.trackIds);
    final colors = SpotifyColors.gradientFor(pl.name);
    final firstArt = tracks.where((t) => t.artPath != null).firstOrNull?.artPath;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.first.withValues(alpha: 0.45),
        title: Text(pl.name),
        actions: [
          if (tracks.length > 1)
            IconButton(
              tooltip: _reordering ? 'Selesai mengurutkan' : 'Urutkan lagu',
              icon: Icon(
                _reordering ? Icons.check_rounded : Icons.swap_vert_rounded,
                color: _reordering ? SpotifyColors.green : null,
              ),
              onPressed: () => setState(() => _reordering = !_reordering),
            ),
          IconButton(
            tooltip: 'Tambah lagu',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddTracksPicker(context, pl),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'rename') {
                await _rename(context, pl);
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    title: const Text('Hapus Playlist?'),
                    content: Text(
                      'Hapus playlist "${pl.name}"? Lagu di dalamnya tetap aman di koleksi.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dCtx, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: SpotifyColors.danger,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(dCtx, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await lib.deletePlaylist(pl);
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Ganti nama')),
              PopupMenuItem(value: 'delete', child: Text('Hapus playlist')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.first.withValues(alpha: 0.45),
                  SpotifyColors.bg,
                ],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: Row(
              children: [
                CoverArt(
                  artPath: firstArt,
                  seed: pl.name,
                  size: 88,
                  radius: 10,
                  fallbackIcon: Icons.queue_music_rounded,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pl.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tracks.length} lagu',
                        style: const TextStyle(
                          color: SpotifyColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (tracks.isNotEmpty) ...[
                  IconButton(
                    tooltip: 'Putar acak',
                    icon: const Icon(Icons.shuffle_rounded),
                    onPressed: () => player.playTracks(tracks, shuffle: true),
                  ),
                  const SizedBox(width: 4),
                  FloatingActionButton.small(
                    heroTag: 'play_pl_${pl.id}',
                    backgroundColor: SpotifyColors.green,
                    foregroundColor: Colors.black,
                    onPressed: () => player.playTracks(tracks),
                    child: const Icon(Icons.play_arrow_rounded, size: 26),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: tracks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Playlist ini masih kosong.',
                          style: TextStyle(color: SpotifyColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => _showAddTracksPicker(context, pl),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Lagu'),
                        ),
                      ],
                    ),
                  )
                : _reordering
                    ? ReorderableListView.builder(
                        padding: const EdgeInsets.only(bottom: 110),
                        itemCount: tracks.length,
                        onReorderItem: (oldIndex, newIndex) =>
                            lib.reorderPlaylist(pl, oldIndex, newIndex),
                        itemBuilder: (_, i) {
                          final t = tracks[i];
                          return ListTile(
                            key: ValueKey(t.id),
                            leading: CoverArt(
                              artPath: t.artPath,
                              seed: t.title,
                              size: 44,
                              radius: 6,
                            ),
                            title: Text(
                              t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              t.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.drag_handle_rounded),
                          );
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 110),
                        itemCount: tracks.length,
                        itemBuilder: (_, i) => TrackTile(
                          track: tracks[i],
                          contextQueue: tracks,
                          index: i,
                          inPlaylist: pl,
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
