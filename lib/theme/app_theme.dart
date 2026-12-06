import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Emerald night + brass — Material 3 themed for Shagunly.
///
/// Token names keep historical aliases (`yellow`, `parchment`) so screens
/// stay stable; values are brass gold and cool mist green.
class AppTheme {
  static const Color yellow = Color(0xFFE8B84A); // brass
  static const Color yellowSoft = Color(0xFFF3DFA0);
  static const Color yellowDark = Color(0xFFC99A2E);
  static const Color black = Color(0xFF071A18); // deep teal ink
  static const Color charcoal = Color(0xFF0D2622);
  static const Color ink = Color(0xFF122E2A);
  static const Color parchment = Color(0xFFEEF4F2); // cool mist
  static const Color muted = Color(0xFF5C6F6A);
  static const Color funded = Color(0xFF1F7A5C);
  static const Color line = Color(0xFFC5D4CF);
  static const Color fieldFill = Color(0xFFF7FBFA);

  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(20));

  static TextTheme get _textTheme {
    final display = GoogleFonts.unbounded;
    final body = GoogleFonts.figtree;

    return TextTheme(
      displayLarge: display(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        height: 1.05,
        color: yellow,
      ),
      displayMedium: display(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.1,
        color: black,
      ),
      displaySmall: display(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        height: 1.15,
        color: black,
      ),
      headlineLarge: display(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: black,
      ),
      headlineMedium: display(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: black,
      ),
      headlineSmall: display(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: black,
      ),
      titleLarge: body(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: black,
      ),
      titleMedium: body(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: black,
      ),
      titleSmall: body(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: black,
      ),
      bodyLarge: body(fontSize: 16, height: 1.45, color: ink),
      bodyMedium: body(fontSize: 14, height: 1.45, color: ink),
      bodySmall: body(fontSize: 12, height: 1.4, color: muted),
      labelLarge: body(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }

  static ThemeData get light {
    final textTheme = _textTheme;
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: black,
      onPrimary: yellow,
      secondary: yellowDark,
      onSecondary: black,
      tertiary: funded,
      onTertiary: Colors.white,
      error: const Color(0xFFB42318),
      onError: Colors.white,
      surface: parchment,
      onSurface: black,
      surfaceContainerHighest: fieldFill,
      outline: line,
    );

    final shape = RoundedRectangleBorder(borderRadius: radiusMd);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: parchment,
      textTheme: textTheme,
      // InkSparkle is Impeller-only; ripple stays reliable on Flutter web.
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: black,
        foregroundColor: yellow,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.unbounded(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: yellow,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: yellow,
        foregroundColor: black,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedTextStyle: GoogleFonts.figtree(fontWeight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: yellow,
          foregroundColor: black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: shape,
          textStyle: GoogleFonts.figtree(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: black,
          foregroundColor: yellow,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: shape,
          textStyle: GoogleFonts.figtree(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: black,
          side: const BorderSide(color: black, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: shape,
          textStyle: GoogleFonts.figtree(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: black,
          textStyle: GoogleFonts.figtree(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: black, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: yellowSoft,
        labelStyle: GoogleFonts.figtree(
          fontWeight: FontWeight.w700,
          color: black,
          fontSize: 12,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      dividerTheme: const DividerThemeData(
        color: line,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: yellowDark,
        linearTrackColor: Color(0xFFD7E4DF),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return black;
          return muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return yellow;
          return line;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: black,
        contentTextStyle: GoogleFonts.figtree(color: parchment),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: fieldFill,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.unbounded(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: black,
        ),
      ),
      cardTheme: CardThemeData(
        color: fieldFill.withValues(alpha: 0.92),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: line),
        ),
      ),
    );
  }
}
