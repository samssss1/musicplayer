import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/jamendo_service.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../widgets/cover_art.dart';
import '../widgets/import_helper.dart';

Future<void> showJamendoClientIdDialog(BuildContext context) async {
  final lib = context.read<LibraryService>();
  final jamendo = context.read<JamendoService>();
  final ctrl = TextEditingController(text: lib.jamendoClientId);

  final saved = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Jamendo Client ID'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daftar aplikasi gratis di devportal.jamendo.com untuk mendapatkan Client ID, lalu tempel di bawah agar bisa mencari & mengunduh ribuan lagu Creative Commons langsung ke perangkat.',
            style: TextStyle(
              fontSize: 13,
              color: SpotifyColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Client ID',
              hintText: 'Contoh: a1b2c3d4',
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse('https://devportal.jamendo.com/'),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Buka devportal.jamendo.com'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );

  if (saved != null) {
    await lib.setSetting('jamendoClientId', saved);
    if (saved.isNotEmpty) {
      await jamendo.search(query: jamendo.lastQuery);
    }
  }
}

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchCtrl = TextEditingController();
  bool _initialFetched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialFetched) {
      _initialFetched = true;
      final jamendo = context.read<JamendoService>();
      if (jamendo.hasClientId && jamendo.results.isEmpty && !jamendo.loading) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) jamendo.search();
        });
      }
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jamendo = context.watch<JamendoService>();
    final lib = context.watch<LibraryService>();
    final player = context.read<PlayerService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Musik Gratis Legal'),
        actions: [
          IconButton(
            tooltip: 'Atur Jamendo Client ID',
            icon: const Icon(Icons.vpn_key_outlined),
            onPressed: () => showJamendoClientIdDialog(context),
          ),
          IconButton(
            tooltip: 'Impor MP3 hasil unduhan',
            icon: const Icon(Icons.file_download_done_rounded),
            onPressed: () => pickAndImportMusic(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: SpotifyColors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: SpotifyColors.green.withValues(alpha: 0.3),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.offline_pin_rounded,
                    color: SpotifyColors.green, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Internet hanya digunakan saat mencari & mengunduh. Setelah terunduh, lagu tersimpan dan diputar 100% offline.',
                    style: TextStyle(fontSize: 12.5, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Katalog Jamendo (Creative Commons)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (!jamendo.hasClientId)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.cloud_download_outlined,
                            color: SpotifyColors.green),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Hubungkan Katalog Jamendo',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Masukkan Jamendo Client ID gratis untuk menjelajah & mengunduh ribuan lagu independen berlisensi Creative Commons langsung ke dalam aplikasi.',
                      style: TextStyle(
                        fontSize: 13,
                        color: SpotifyColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => showJamendoClientIdDialog(context),
                          icon: const Icon(Icons.key_rounded, size: 18),
                          label: const Text('Masukkan Client ID'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(
                            Uri.parse('https://www.jamendo.com/start'),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 17),
                          label: const Text('Buka Web Jamendo'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else ...[
            TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (q) => jamendo.search(query: q),
              decoration: InputDecoration(
                hintText: 'Cari lagu atau artis bebas royalti di Jamendo…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward_rounded),
                  onPressed: () => jamendo.search(query: _searchCtrl.text),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: jamendoGenres.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final g = jamendoGenres[i];
                  final label = g.isEmpty
                      ? 'Populer'
                      : '${g[0].toUpperCase()}${g.substring(1)}';
                  final selected = jamendo.activeTag == g;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) =>
                        jamendo.search(query: _searchCtrl.text, tag: g),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            if (jamendo.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (jamendo.error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        jamendo.error!,
                        style: const TextStyle(color: SpotifyColors.danger),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          FilledButton.tonal(
                            onPressed: () =>
                                jamendo.search(query: _searchCtrl.text),
                            child: const Text('Coba lagi'),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => showJamendoClientIdDialog(context),
                            child: const Text('Ubah Client ID'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else if (jamendo.results.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Tidak ada lagu ditemukan. Coba kata kunci atau genre lain.',
                    style: TextStyle(color: SpotifyColors.textSecondary),
                  ),
                ),
              )
            else
              ...jamendo.results.map((jt) {
                final prog = jamendo.downloading[jt.id];
                final saved = jamendo.isAlreadyInLibrary(jt);
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: CoverArt(
                    imageUrl: jt.imageUrl,
                    seed: '${jt.artistName}-${jt.albumName}',
                    size: 50,
                    radius: 8,
                  ),
                  title: Text(
                    jt.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${jt.artistName} • ${formatDuration(jt.duration)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: SpotifyColors.textSecondary,
                    ),
                  ),
                  trailing: prog != null
                      ? SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            value: prog >= 0 ? prog : null,
                          ),
                        )
                      : saved
                          ? IconButton(
                              tooltip: 'Putar dari koleksi offline',
                              icon: const Icon(
                                Icons.play_circle_fill_rounded,
                                color: SpotifyColors.green,
                                size: 30,
                              ),
                              onPressed: () {
                                final match = lib.tracks.where((t) =>
                                    t.title.toLowerCase() ==
                                        jt.name.toLowerCase() &&
                                    t.artist.toLowerCase() ==
                                        jt.artistName.toLowerCase());
                                if (match.isNotEmpty) {
                                  player.playTracks([match.first]);
                                }
                              },
                            )
                          : IconButton(
                              tooltip: 'Unduh untuk offline',
                              icon: const Icon(Icons.download_for_offline_outlined),
                              onPressed: () async {
                                try {
                                  final t = await jamendo.download(jt);
                                  if (t != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '"${t.title}" tersimpan ke koleksi offline.',
                                        ),
                                        action: SnackBarAction(
                                          label: 'Putar',
                                          onPressed: () =>
                                              player.playTracks([t]),
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Gagal mengunduh: $e'),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                );
              }),
          ],

          const SizedBox(height: 24),
          const Text(
            'Sumber Musik Legal & Bebas Royalti Lainnya',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Unduh file audio (MP3/FLAC/WAV) dari situs legal berikut, lalu impor ke aplikasi untuk didengarkan secara offline kapan saja:',
            style: TextStyle(
              fontSize: 13,
              color: SpotifyColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          ...freeMusicPortals.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SpotifyColors.surfaceHighlight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          p.badge,
                          style: const TextStyle(
                            fontSize: 11,
                            color: SpotifyColors.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      p.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: SpotifyColors.textSecondary,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.open_in_new_rounded,
                    size: 20,
                    color: SpotifyColors.textSecondary,
                  ),
                  onTap: () => launchUrl(
                    Uri.parse(p.url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => pickAndImportMusic(context),
            icon: const Icon(Icons.folder_open_rounded),
            label: const Text('Impor File Musik yang Sudah Diunduh'),
          ),
        ],
      ),
    );
  }
}
