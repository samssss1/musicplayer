import 'dart:io';

import 'package:flutter/material.dart';

import '../theme.dart';

class CoverArt extends StatelessWidget {
  final String? artPath;
  final String? imageUrl;
  final String seed;
  final double size;
  final double radius;
  final IconData fallbackIcon;
  final List<Color>? customGradient;

  const CoverArt({
    super.key,
    this.artPath,
    this.imageUrl,
    required this.seed,
    this.size = 48,
    this.radius = 6,
    this.fallbackIcon = Icons.music_note_rounded,
    this.customGradient,
  });

  Widget _placeholder() {
    final colors = customGradient ?? SpotifyColors.gradientFor(seed);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          color: Colors.white.withValues(alpha: 0.9),
          size: (size * 0.44).clamp(16, 72),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (artPath != null && artPath!.isNotEmpty) {
      child = Image.file(
        File(artPath!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      child = Image.network(
        imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    } else {
      child = _placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: size, height: size, child: child),
    );
  }
}
