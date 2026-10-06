import 'package:flutter/material.dart';

/// One selectable note colour, with a variant for each brightness.
///
/// The light variants are soft pastels and the dark variants are deep, muted
/// versions of the same hue, so the theme's own ink colour stays readable on
/// every swatch and cards never compute their own text colour.
class NoteSwatch {
  const NoteSwatch(this.name, this.light, this.dark);

  final String name;
  final Color light;
  final Color dark;

  Color resolve(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

class NotePalette {
  const NotePalette._();

  /// Ten hues that sit next to each other without clashing: a neutral paper
  /// white first, then warm tones drifting to cool ones.
  static const swatches = <NoteSwatch>[
    NoteSwatch('Paper', Color(0xFFFFFDFA), Color(0xFF2A2731)),
    NoteSwatch('Blush', Color(0xFFFFDDE4), Color(0xFF4B2F38)),
    NoteSwatch('Peach', Color(0xFFFFE0C9), Color(0xFF4C3527)),
    NoteSwatch('Butter', Color(0xFFFFF1BE), Color(0xFF4A4223)),
    NoteSwatch('Matcha', Color(0xFFDDEFCB), Color(0xFF2F4030)),
    NoteSwatch('Mint', Color(0xFFCFEFE4), Color(0xFF234039)),
    NoteSwatch('Sky', Color(0xFFD5E9FA), Color(0xFF24394D)),
    NoteSwatch('Peri', Color(0xFFDEDEFA), Color(0xFF31314E)),
    NoteSwatch('Lilac', Color(0xFFEFD9F5), Color(0xFF3E2C48)),
    NoteSwatch('Clay', Color(0xFFEDE0D4), Color(0xFF3D352C)),
  ];

  /// Tolerates an out-of-range index so a note written by a future version
  /// with more colours still renders instead of crashing.
  static NoteSwatch at(int index) =>
      swatches[index.clamp(0, swatches.length - 1)];

  static Color colorOf(int index, Brightness brightness) =>
      at(index).resolve(brightness);

  /// A deeper relative of the swatch, for the washi tape and other accents
  /// that need to read against the card itself.
  static Color accentOf(int index, Brightness brightness) {
    final base = colorOf(index, brightness);
    return brightness == Brightness.dark
        ? Color.lerp(base, Colors.white, 0.16)!
        : Color.lerp(base, const Color(0xFF6B5B7B), 0.22)!;
  }
}
