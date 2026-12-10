import 'package:flutter/material.dart';

const Color seedColor = Color(0xFF0E7C66);

ThemeData buildAppTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );
  final background = dark ? const Color(0xFF101418) : const Color(0xFFF3F0E8);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
  );
}

class BoardPalette {
  const BoardPalette({
    required this.cell,
    required this.peer,
    required this.selected,
    required this.same,
    required this.ink,
    required this.entry,
    required this.hint,
    required this.note,
    required this.line,
    required this.thick,
    required this.error,
    required this.errorBg,
    required this.key,
    required this.keyText,
  });

  final Color cell;
  final Color peer;
  final Color selected;
  final Color same;
  final Color ink;
  final Color entry;
  final Color hint;
  final Color note;
  final Color line;
  final Color thick;
  final Color error;
  final Color errorBg;
  final Color key;
  final Color keyText;

  static const light = BoardPalette(
    cell: Color(0xFFF7F4EE),
    peer: Color(0xFFE5F2ED),
    selected: Color(0xFFB7DDD2),
    same: Color(0xFFD3EBE3),
    ink: Color(0xFF1B2430),
    entry: Color(0xFF0B6B58),
    hint: Color(0xFFB86E00),
    note: Color(0xFF5C6B7A),
    line: Color(0xFFC5CED6),
    thick: Color(0xFF1B2430),
    error: Color(0xFFC63636),
    errorBg: Color(0xFFF8D7D3),
    key: Color(0xFFE7F3EF),
    keyText: Color(0xFF14302A),
  );

  static const dark = BoardPalette(
    cell: Color(0xFF1A2128),
    peer: Color(0xFF243038),
    selected: Color(0xFF1E4D42),
    same: Color(0xFF173E36),
    ink: Color(0xFFE8EEF2),
    entry: Color(0xFF7DDBC4),
    hint: Color(0xFFF0C36A),
    note: Color(0xFF9AABBA),
    line: Color(0xFF3A4650),
    thick: Color(0xFFE8EEF2),
    error: Color(0xFFFF8A80),
    errorBg: Color(0xFF4A2C30),
    key: Color(0xFF243038),
    keyText: Color(0xFFE8EEF2),
  );

  static BoardPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
