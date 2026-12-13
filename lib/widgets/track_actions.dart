import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/track.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'cover_art.dart';
import 'import_helper.dart';

Future<Playlist?> showCreatePlaylistDialog(
  BuildContext context, {
  String? initialTrackId,
}) async {
  final ctrl = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Playlist Baru'),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          hintText: 'Nama playlist (mis. Santai Malam)',
        ),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text),
          child: const Text('Buat'),
        ),
      ],
    ),
  );
  if (name == null || !context.mounted) return null;
  final lib = context.read<LibraryService>();
  final pl = await lib.createPlaylist(
    name,
    trackIds: initialTrackId != null ? [initialTrackId] : null,
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Playlist "${pl.name}" dibuat.')),
    );
  }
  return pl;
}

Future<void> showAddToPlaylistSheet(BuildContext context, Track track) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final lib = ctx.watch<LibraryService>();
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tambahkan ke Playlist',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: SpotifyColors.green.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_rounded, color: SpotifyColors.green),
                ),
                title: const Text('Playlist baru'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await showCreatePlaylistDialog(context, initialTrackId: track.id);
                },
              ),
              if (lib.playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Belum ada playlist. Ketuk "Playlist baru" untuk membuat.',
                    style: TextStyle(color: SpotifyColors.textSecondary),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: lib.playlists.length,
                    itemBuilder: (_, i) {
                      final p = lib.playlists[i];
                      final exists = p.trackIds.contains(track.id);
                      return ListTile(
                        leading: CoverArt(
                          seed: p.name,
                          size: 44,
                          radius: 8,
                          fallbackIcon: Icons.queue_music_rounded,
                        ),
                        title: Text(p.name),
                        subtitle: Text('${p.trackIds.length} lagu'),
                        trailing: exists
                            ? const Icon(Icons.check_circle_rounded,
                                color: SpotifyColors.green)
                            : const Icon(Icons.add_circle_outline_rounded),
                        onTap: () async {
                          final added = await lib.addToPlaylist(p, track.id);
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'Ditambahkan ke "${p.name}".'
                                    : 'Lagu sudah ada di "${p.name}".',
                              ),
                            ),
                          );
                        },
                      );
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

Future<void> showEditTrackDialog(BuildContext context, Track track) async {
  final titleCtrl = TextEditingController(text: track.title);
  final artistCtrl = TextEditingController(text: track.artist);
  final albumCtrl = TextEditingController(text: track.album);

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Edit Info Lagu'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Judul lagu'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: artistCtrl,
              decoration: const InputDecoration(labelText: 'Artis'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: albumCtrl,
              decoration: const InputDecoration(labelText: 'Album'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );

  if (saved == true && context.mounted) {
    await context.read<LibraryService>().updateInfo(
          track,
          title: titleCtrl.text,
          artist: artistCtrl.text,
          album: albumCtrl.text,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Info lagu diperbarui.')),
      );
    }
  }
}

Future<void> showTrackActionsSheet(
  BuildContext context,
  Track track, {
  Playlist? inPlaylist,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final lib = ctx.watch<LibraryService>();
      final player = ctx.read<PlayerService>();
      final fav = lib.isFavorite(track.id);

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    CoverArt(
                      artPath: track.artPath,
                      seed: '${track.artist}-${track.album}',
                      size: 54,
                      radius: 8,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${track.artist} • ${track.album}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: SpotifyColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: fav ? SpotifyColors.green : SpotifyColors.textSecondary,
                      ),
                      onPressed: () => lib.toggleFavorite(track.id),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16),
              ListTile(
                leading: const Icon(Icons.playlist_play_rounded),
                title: const Text('Putar berikutnya'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await player.playNext(track);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('"${track.title}" diputar berikutnya.')),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.queue_music_rounded),
                title: const Text('Tambahkan ke antrean'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await player.addToQueue(track);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('"${track.title}" masuk ke antrean.')),
                    );
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  fav ? Icons.heart_broken_outlined : Icons.favorite_border_rounded,
                ),
                title: Text(fav ? 'Hapus dari Lagu Disukai' : 'Tambah ke Lagu Disukai'),
                onTap: () async {
                  await lib.toggleFavorite(track.id);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.playlist_add_rounded),
                title: const Text('Tambahkan ke playlist…'),
                onTap: () {
                  Navigator.pop(ctx);
                  showAddToPlaylistSheet(context, track);
                },
              ),
              if (inPlaylist != null)
                ListTile(
                  leading: const Icon(Icons.remove_circle_outline_rounded),
                  title: Text('Hapus dari "${inPlaylist.name}"'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await lib.removeFromPlaylist(inPlaylist, track.id);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.lyrics_outlined),
                title: Text(
                  track.lyricsPath == null
                      ? 'Lampirkan file lirik (.lrc)'
                      : 'Ganti file lirik (.lrc)',
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await pickAndAttachLyrics(context, track);
                },
              ),
              if (track.lyricsPath != null)
                ListTile(
                  leading: const Icon(Icons.subtitles_off_outlined),
                  title: const Text('Hapus lirik terlampir'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await lib.removeLyrics(track);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lirik dihapus.')),
                      );
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit info lagu'),
                onTap: () {
                  Navigator.pop(ctx);
                  showEditTrackDialog(context, track);
                },
              ),
              if (track.license != null && track.license!.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Lihat lisensi lagu'),
                  subtitle: Text(
                    track.license!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final uri = Uri.tryParse(track.license!);
                    if (uri != null) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: SpotifyColors.danger),
                title: const Text(
                  'Hapus dari perangkat',
                  style: TextStyle(color: SpotifyColors.danger),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('Hapus lagu?'),
                      content: Text(
                        'Hapus "${track.title}" dari penyimpanan aplikasi secara permanen?',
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
                    if (player.currentTrack?.id == track.id) {
                      await player.player.stop();
                    }
                    await lib.deleteTrack(track);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('"${track.title}" dihapus.')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
