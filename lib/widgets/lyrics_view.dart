import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lyrics.dart';
import '../models/track.dart';
import '../services/library_service.dart';
import '../services/player_service.dart';
import '../theme.dart';
import 'import_helper.dart';

class LyricsView extends StatefulWidget {
  final Track track;

  const LyricsView({super.key, required this.track});

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> {
  final _scrollCtrl = ScrollController();
  Lyrics? _lyrics;
  bool _loading = true;
  String? _loadedKey;
  int _lastScrolledIndex = -1;

  static const double _itemExtent = 54.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureLoaded();
  }

  @override
  void didUpdateWidget(covariant LyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensureLoaded();
  }

  Future<void> _ensureLoaded() async {
    final key = '${widget.track.id}::${widget.track.lyricsPath ?? ''}';
    if (_loadedKey == key) return;
    _loadedKey = key;
    setState(() {
      _loading = true;
      _lastScrolledIndex = -1;
    });
    final raw = await context.read<LibraryService>().readLyrics(widget.track);
    if (!mounted) return;
    setState(() {
      _lyrics = (raw == null || raw.trim().isEmpty) ? null : Lyrics.parse(raw);
      _loading = false;
    });
  }

  void _autoScrollTo(int idx) {
    if (idx < 0 || idx == _lastScrolledIndex || !_scrollCtrl.hasClients) return;
    _lastScrolledIndex = idx;
    final viewport = _scrollCtrl.position.viewportDimension;
    final target = (idx * _itemExtent - viewport * 0.35).clamp(
      0.0,
      _scrollCtrl.position.maxScrollExtent,
    );
    _scrollCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final lyrics = _lyrics;
    if (lyrics == null || lyrics.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lyrics_outlined,
                size: 46,
                color: SpotifyColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Belum ada lirik untuk lagu ini',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Lampirkan file .lrc (sinkron waktu) atau .txt agar lirik tampil mengikuti ketukan lagu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: SpotifyColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final ok = await pickAndAttachLyrics(context, widget.track);
                  if (ok && mounted) {
                    _loadedKey = null;
                    await _ensureLoaded();
                  }
                },
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Lampirkan File .LRC'),
              ),
            ],
          ),
        ),
      );
    }

    final player = context.read<PlayerService>().player;

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: StreamBuilder<Duration>(
        stream: player.positionStream,
        builder: (context, snap) {
          final pos = snap.data ?? player.position;
          final active = lyrics.indexAt(pos);
          if (lyrics.synced && active >= 0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _autoScrollTo(active);
            });
          }

          return ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            itemExtent: lyrics.synced ? _itemExtent : null,
            itemCount: lyrics.lines.length,
            itemBuilder: (_, i) {
              final line = lyrics.lines[i];
              final isActive = lyrics.synced && i == active;
              final isPast = lyrics.synced && active >= 0 && i < active;

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: lyrics.synced ? () => player.seek(line.time) : null,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: lyrics.synced ? 4 : 8,
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: isActive ? 20 : 16.5,
                        fontWeight:
                            isActive ? FontWeight.w800 : FontWeight.w600,
                        color: !lyrics.synced
                            ? Colors.white.withValues(alpha: 0.9)
                            : isActive
                                ? Colors.white
                                : isPast
                                    ? Colors.white38
                                    : Colors.white60,
                        height: 1.3,
                      ),
                      child: Text(
                        line.text.isEmpty ? '♪' : line.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
