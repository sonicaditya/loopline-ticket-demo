import 'package:flutter/material.dart';

/// Change the brand here: every screen reads its colours from this file.
class Palette {
  const Palette({
    required this.background,
    required this.soft,
    required this.ink,
    required this.muted,
    required this.line,
    required this.link,
    required this.surround,
  });

  static const red = Color(0xFFD63A22);
  static const redDark = Color(0xFF8E2412);
  static const plum = Color(0xFF4A1935);

  static const _light = Palette(
    background: Color(0xFFFFFFFF),
    soft: Color(0xFFFDEEE8),
    ink: Color(0xFF2B1420),
    muted: Color(0xFF735963),
    line: Color(0xFFE6CFC7),
    link: Color(0xFFB72C17),
    surround: Color(0xFFF7C9B8),
  );
  static const _dark = Palette(
    background: Color(0xFF1D1218),
    soft: Color(0xFF30202A),
    ink: Color(0xFFFBEEE9),
    muted: Color(0xFFC4A9B1),
    line: Color(0xFF513944),
    link: Color(0xFFFF9A83),
    surround: Color(0xFF2B1420),
  );

  final Color background, soft, ink, muted, line, link, surround;

  static Palette from(Brightness b) => b == Brightness.dark ? _dark : _light;
  static Palette of(BuildContext context) =>
      from(Theme.of(context).brightness);
}
