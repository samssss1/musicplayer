/// Parser lirik LRC sederhana: mendukung beberapa timestamp per baris,
/// format [mm:ss], [mm:ss.xx], [mm:ss.xxx], dan tag offset.
class LyricLine {
  final Duration time;
  final String text;
  const LyricLine(this.time, this.text);
}

class Lyrics {
  final List<LyricLine> lines;

  /// true jika ada timestamp (bisa disorot mengikuti lagu).
  final bool synced;
  const Lyrics(this.lines, this.synced);

  bool get isEmpty => lines.isEmpty;

  static final _timeTag = RegExp(r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]');
  static final _offsetTag = RegExp(r'^\[offset:\s*([+-]?\d+)\]', caseSensitive: false);
  static final _metaTag = RegExp(r'^\[[a-zA-Z]+:.*\]$');

  static Lyrics parse(String raw) {
    var offset = 0;
    final out = <LyricLine>[];
    final plain = <String>[];
    for (final rawLine in raw.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final off = _offsetTag.firstMatch(line);
      if (off != null) {
        offset = int.tryParse(off.group(1)!) ?? 0;
        continue;
      }
      final matches = _timeTag.allMatches(line).toList();
      if (matches.isEmpty) {
        if (!_metaTag.hasMatch(line)) plain.add(line);
        continue;
      }
      final text = line.substring(matches.last.end).trim();
      for (final m in matches) {
        final min = int.parse(m.group(1)!);
        final sec = int.parse(m.group(2)!);
        final fracStr = m.group(3);
        var ms = 0;
        if (fracStr != null) {
          ms = int.parse(fracStr.padRight(3, '0').substring(0, 3));
        }
        final t = Duration(minutes: min, seconds: sec, milliseconds: ms - offset);
        out.add(LyricLine(t.isNegative ? Duration.zero : t, text));
      }
    }
    if (out.isNotEmpty) {
      out.sort((a, b) => a.time.compareTo(b.time));
      return Lyrics(out, true);
    }
    return Lyrics(plain.map((l) => LyricLine(Duration.zero, l)).toList(), false);
  }

  /// Indeks baris aktif untuk posisi tertentu (-1 bila belum mulai).
  int indexAt(Duration position) {
    if (!synced) return -1;
    var lo = 0, hi = lines.length - 1, ans = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (lines[mid].time <= position) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }
}
