import 'package:flutter/material.dart';

class AppTheme {
  // ── Marca Yummy (morado + lavanda, tarjetas blancas, fondo gris suave) ──
  static const Color purplePrimary = Color(0xFF7B4FD8);
  static const Color purpleDark = Color(0xFF5B31C4);
  static const Color purpleLight = Color(0xFFC9B4F5);
  static const Color goldAccent = Color(0xFFF2B233);
  static const Color goldLight = Color(0xFFFDF3E2);
  static const Color creamBackground = Color(0xFFF5F4F6);
  static const Color darkBackground = Color(0xFF131020);
  static const Color darkCard = Color(0xFF201A32);
  static const Color textLight = Color(0xFFD8CDF2);
  static const Color textDark = Color(0xFF1A1523);

  // ── Tokens Yummy ──
  static const Color lavanda = Color(0xFFEDE7FB);
  static const Color lavandaFuerte = Color(0xFFE2D7FA);
  static const Color ink = Color(0xFF1A1523);
  static const Color inkSuave = Color(0xFF6E6880);
  static const Color borde = Color(0xFFEFEDF4);
  static const Color exito = Color(0xFF22B07D);
  static const Color superficie = Colors.white;
  static const double radio = 22;

  static const LinearGradient degradadoMarca = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6D3FD1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> get sombraSuave => const [
        BoxShadow(color: Color(0x121A1523), blurRadius: 18, offset: Offset(0, 6)),
      ];

  static const Map<String, int> paletteSeeds = {
    'purple': 0xFF6A1B9A,
    'blue': 0xFF1565C0,
    'green': 0xFF2E7D32,
    'red': 0xFFC62828,
    'amber': 0xFFFF8F00,
  };

  static const Map<String, int> paletteBgLight = {
    'purple': 0xFFF5F4F6,
    'blue': 0xFFE3F2FD,
    'green': 0xFFE8F5E9,
    'red': 0xFFFFEBEE,
    'amber': 0xFFFFF8E1,
  };

  static const Map<String, int> paletteBgDark = {
    'purple': 0xFF131020,
    'blue': 0xFF0D1B2A,
    'green': 0xFF0A1F0E,
    'red': 0xFF2A0D0D,
    'amber': 0xFF2A1F0D,
  };

  static int _bgFor(String palette, Brightness brightness) {
    return brightness == Brightness.light
        ? (paletteBgLight[palette] ?? paletteBgLight['purple']!)
        : (paletteBgDark[palette] ?? paletteBgDark['purple']!);
  }

  static Color _seedFor(String palette) {
    return Color(paletteSeeds[palette] ?? paletteSeeds['purple']!);
  }

  static ThemeData themeFor(String palette, ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final seed = _seedFor(palette);
    final bg = Color(_bgFor(palette, brightness));

    final cs = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: isDark ? null : seed,
      surface: bg,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: isDark ? Colors.white : ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? darkCard : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radio)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF2D1B4E) : Colors.white,
        indicatorColor: cs.primary.withAlpha(isDark ? 40 : 80),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) {
            return TextStyle(
              color: isDark ? cs.primary : const Color(0xFF6A1B9A),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            );
          }
          return const TextStyle(color: Colors.grey, fontSize: 12);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: purplePrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: purplePrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? darkCard : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: purplePrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }

  static ThemeData lightTheme = themeFor('purple', ThemeMode.light);
  static ThemeData darkTheme = themeFor('purple', ThemeMode.dark);
}
