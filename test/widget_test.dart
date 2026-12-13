import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:musicplayer/main.dart';
import 'package:musicplayer/models/lyrics.dart';
import 'package:musicplayer/models/track.dart';
import 'package:musicplayer/services/jamendo_service.dart';
import 'package:musicplayer/services/library_service.dart';
import 'package:musicplayer/services/player_service.dart';
import 'package:musicplayer/theme.dart';

void main() {
  group('Lyrics LRC parser', () {
    test('parses synced LRC timestamps, offset, and finds active line', () {
      const raw = '''
[ti:Lagu Uji]
[offset:500]
[00:05.00]Baris pertama
[00:10.50][00:20.00]Reff berulang
''';
      final lyrics = Lyrics.parse(raw);
      expect(lyrics.synced, isTrue);
      expect(lyrics.lines.length, 3);
      // 5.00s - 0.5s offset = 4.5s
      expect(lyrics.lines.first.time, const Duration(milliseconds: 4500));
      expect(lyrics.lines.first.text, 'Baris pertama');

      expect(lyrics.indexAt(const Duration(seconds: 2)), -1);
      expect(lyrics.indexAt(const Duration(seconds: 5)), 0);
      expect(lyrics.indexAt(const Duration(seconds: 12)), 1);
      expect(lyrics.indexAt(const Duration(seconds: 21)), 2);
    });

    test('falls back to unsynced plain lyrics when no timestamps exist', () {
      final lyrics = Lyrics.parse('Bait satu\nBait dua');
      expect(lyrics.synced, isFalse);
      expect(lyrics.lines.length, 2);
      expect(lyrics.indexAt(const Duration(seconds: 10)), -1);
    });
  });

  group('Track & Playlist serialization', () {
    test('round-trips Track and Playlist through JSON', () {
      final t = Track(
        id: 't1',
        title: 'Senja',
        artist: 'Indie',
        album: 'Akustik',
        path: '/music/senja.mp3',
        durationMs: 185000,
        source: 'jamendo',
        license: 'https://creativecommons.org/licenses/by/4.0/',
      );
      final copy = Track.fromJson(t.toJson());
      expect(copy.id, 't1');
      expect(copy.title, 'Senja');
      expect(copy.duration, const Duration(seconds: 185));
      expect(formatDuration(copy.duration), '3:05');

      final pl = Playlist(id: 'p1', name: 'Santai', trackIds: ['t1']);
      final plCopy = Playlist.fromJson(pl.toJson());
      expect(plCopy.name, 'Santai');
      expect(plCopy.trackIds, ['t1']);
    });
  });

  testWidgets('OfflineMusicApp renders Spotify-style shell and tabs',
      (WidgetTester tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final lib = LibraryService()
      ..loaded = true
      ..musicDir = Directory.systemTemp;
    final player = PlayerService(lib);
    final jamendo = JamendoService(lib);

    await tester.pumpWidget(
      OfflineMusicApp(
        library: lib,
        player: player,
        jamendo: jamendo,
      ),
    );
    await tester.pump();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Koleksi'), findsOneWidget);
    expect(find.text('Jelajah'), findsOneWidget);
    expect(find.text('Koleksi Musik Offline Pribadimu'), findsOneWidget);

    await tester.tap(find.text('Cari'));
    await tester.pump();
    expect(find.text('Jelajahi Koleksi Offline'), findsOneWidget);
  });
}
