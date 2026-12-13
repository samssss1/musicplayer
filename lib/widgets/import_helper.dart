import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/track.dart';
import '../services/library_service.dart';

Future<void> pickAndImportMusic(BuildContext context) async {
  final library = context.read<LibraryService>();
  try {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Pilih file musik atau lirik (.lrc)',
      type: FileType.custom,
      allowedExtensions: [...audioExtensions, 'lrc'],
    );
    if (files.isEmpty) return;
    final paths = files.map((f) => f.path).whereType<String>().toList();
    if (paths.isEmpty) return;
    final added = await library.importFiles(paths);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added > 0
              ? '$added lagu berhasil ditambahkan ke koleksi offline.'
              : 'File sudah ada di koleksi atau lirik berhasil diperbarui.',
        ),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal mengimpor file: $e')),
    );
  }
}

Future<bool> pickAndAttachLyrics(BuildContext context, Track track) async {
  final library = context.read<LibraryService>();
  try {
    final file = await FilePicker.pickFile(
      dialogTitle: 'Pilih file lirik (.lrc / .txt)',
      type: FileType.custom,
      allowedExtensions: const ['lrc', 'txt'],
    );
    if (file?.path == null) return false;
    await library.attachLyrics(track, file!.path!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lirik ditambahkan untuk "${track.title}".')),
      );
    }
    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal melampirkan lirik: $e')),
      );
    }
    return false;
  }
}
