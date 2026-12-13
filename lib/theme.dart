import 'package:flutter/material.dart';

class SpotifyColors {
  static const bg = Color(0xFF121212);
  static const surface = Color(0xFF181818);
  static const surfaceElevated = Color(0xFF242424);
  static const surfaceHighlight = Color(0xFF2E2E2E);
  static const green = Color(0xFF1DB954);
  static const greenBright = Color(0xFF1ED760);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB3B3B3);
  static const textMuted = Color(0xFF7A7A7A);
  static const danger = Color(0xFFE91429);

  static const List<List<Color>> _gradients = [
    [Color(0xFF1DB954), Color(0xFF0F4C25)],
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    [Color(0xFFE91429), Color(0xFF6B0913)],
    [Color(0xFF00B4DB), Color(0xFF00527A)],
    [Color(0xFFF7971E), Color(0xFF8A3B00)],
    [Color(0xFFEC008C), Color(0xFF6E0B45)],
    [Color(0xFF11998E), Color(0xFF0B4F4A)],
    [Color(0xFF396AFC), Color(0xFF162B75)],
  ];

  static List<Color> gradientFor(String seed) {
    var hash = 0;
    for (final c in seed.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return _gradients[hash % _gradients.length];
  }
}

String formatDuration(Duration d) {
  if (d.isNegative) return '0:00';
  final totalSec = d.inSeconds;
  final h = totalSec ~/ 3600;
  final m = (totalSec % 3600) ~/ 60;
  final s = (totalSec % 60).toString().padLeft(2, '0');
  if (h > 0) {
    return '$h:${m.toString().padLeft(2, '0')}:$s';
  }
  return '$m:$s';
}

ThemeData buildSpotifyTheme() {
  const scheme = ColorScheme.dark(
    primary: SpotifyColors.green,
    onPrimary: Colors.black,
    secondary: SpotifyColors.greenBright,
    onSecondary: Colors.black,
    surface: SpotifyColors.surface,
    onSurface: SpotifyColors.textPrimary,
    error: SpotifyColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: SpotifyColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: SpotifyColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: SpotifyColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: SpotifyColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SpotifyColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: SpotifyColors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SpotifyColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SpotifyColors.surfaceHighlight,
      contentTextStyle: const TextStyle(color: SpotifyColors.textPrimary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: SpotifyColors.surfaceElevated,
      selectedColor: SpotifyColors.green,
      disabledColor: SpotifyColors.surface,
      labelStyle: const TextStyle(
        color: SpotifyColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colors.black,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: SpotifyColors.textPrimary,
      inactiveTrackColor: Color(0xFF4D4D4D),
      thumbColor: SpotifyColors.textPrimary,
      overlayColor: Color(0x291DB954),
      trackHeight: 3.5,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SpotifyColors.surfaceElevated,
      hintStyle: const TextStyle(color: SpotifyColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: SpotifyColors.green, width: 1.5),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF282828),
      thickness: 1,
    ),
  );
}
