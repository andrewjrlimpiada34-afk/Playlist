import 'package:flutter/material.dart';

class ClayPalette extends ThemeExtension<ClayPalette> {
  const ClayPalette({
    required this.isDark,
    required this.canvas,
    required this.canvasAlt,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceRecessed,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.ink,
    required this.muted,
    required this.shadowDark,
    required this.shadowLight,
    required this.innerHighlight,
    required this.innerShadow,
    required this.navSurface,
    required this.danger,
  });

  final bool isDark;
  final Color canvas;
  final Color canvasAlt;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceRecessed;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color ink;
  final Color muted;
  final Color shadowDark;
  final Color shadowLight;
  final Color innerHighlight;
  final Color innerShadow;
  final Color navSurface;
  final Color danger;

  @override
  ClayPalette copyWith({
    bool? isDark,
    Color? canvas,
    Color? canvasAlt,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceRecessed,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? ink,
    Color? muted,
    Color? shadowDark,
    Color? shadowLight,
    Color? innerHighlight,
    Color? innerShadow,
    Color? navSurface,
    Color? danger,
  }) => ClayPalette(
    isDark: isDark ?? this.isDark,
    canvas: canvas ?? this.canvas,
    canvasAlt: canvasAlt ?? this.canvasAlt,
    surface: surface ?? this.surface,
    surfaceElevated: surfaceElevated ?? this.surfaceElevated,
    surfaceRecessed: surfaceRecessed ?? this.surfaceRecessed,
    accent: accent ?? this.accent,
    accentSoft: accentSoft ?? this.accentSoft,
    onAccent: onAccent ?? this.onAccent,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    shadowDark: shadowDark ?? this.shadowDark,
    shadowLight: shadowLight ?? this.shadowLight,
    innerHighlight: innerHighlight ?? this.innerHighlight,
    innerShadow: innerShadow ?? this.innerShadow,
    navSurface: navSurface ?? this.navSurface,
    danger: danger ?? this.danger,
  );

  @override
  ClayPalette lerp(ThemeExtension<ClayPalette>? other, double t) {
    if (other is! ClayPalette) return this;
    return ClayPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasAlt: Color.lerp(canvasAlt, other.canvasAlt, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceRecessed: Color.lerp(surfaceRecessed, other.surfaceRecessed, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t)!,
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t)!,
      innerHighlight: Color.lerp(innerHighlight, other.innerHighlight, t)!,
      innerShadow: Color.lerp(innerShadow, other.innerShadow, t)!,
      navSurface: Color.lerp(navSurface, other.navSurface, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension ClayThemeContext on BuildContext {
  ClayPalette get clay =>
      Theme.of(this).extension<ClayPalette>() ?? PlaylistTheme.clayOf(0, false);
}

abstract final class PlaylistTheme {
  static const background = Color(0xFFEFEAF8);
  static const surface = Color(0xFFFAF7FF);
  static const muted = Color(0xFF6E6385);

  static const seeds = [
    Color(0xFF8B6DBB),
    Color(0xFFC86F95),
    Color(0xFF4F9D83),
    Color(0xFF1A1A1C),
    Color(0xFFE8915C),
  ];

  static const paletteNames = [
    'Lavender',
    'Rose',
    'Sage',
    'Monochrome',
    'Kahel',
  ];

  static const _lightPalettes = [
    // 0: Lavender Clay (harmonizes directly with the 3D purple clay P logo)
    ClayPalette(
      isDark: false,
      canvas: Color(0xFFEFEAF8),
      canvasAlt: Color(0xFFE3D9F4),
      surface: Color(0xFFFAF7FF),
      surfaceElevated: Color(0xFFFFFFFF),
      surfaceRecessed: Color(0xFFE7DFF5),
      accent: Color(0xFF8768B8),
      accentSoft: Color(0xFFC9B4EC),
      onAccent: Color(0xFFFFFFFF),
      ink: Color(0xFF261D3A),
      muted: Color(0xFF6E6386),
      shadowDark: Color(0xFFCABCE3),
      shadowLight: Color(0xFFFFFFFF),
      innerHighlight: Color(0xFFFFFFFF),
      innerShadow: Color(0xFFD6C9EC),
      navSurface: Color(0xFFFCFAFF),
      danger: Color(0xFFD15872),
    ),
    // 1: Rose Clay
    ClayPalette(
      isDark: false,
      canvas: Color(0xFFF9EEF3),
      canvasAlt: Color(0xFFF1DDE7),
      surface: Color(0xFFFFF9FC),
      surfaceElevated: Color(0xFFFFFFFF),
      surfaceRecessed: Color(0xFFF2E2EA),
      accent: Color(0xFFC36A90),
      accentSoft: Color(0xFFF1B8D0),
      onAccent: Color(0xFFFFFFFF),
      ink: Color(0xFF391E2C),
      muted: Color(0xFF816272),
      shadowDark: Color(0xFFE1C0D0),
      shadowLight: Color(0xFFFFFFFF),
      innerHighlight: Color(0xFFFFFFFF),
      innerShadow: Color(0xFFEBC9D9),
      navSurface: Color(0xFFFFFBFD),
      danger: Color(0xFFC94A60),
    ),
    // 2: Sage Clay
    ClayPalette(
      isDark: false,
      canvas: Color(0xFFEAF5F0),
      canvasAlt: Color(0xFFD9ECE3),
      surface: Color(0xFFF8FDFB),
      surfaceElevated: Color(0xFFFFFFFF),
      surfaceRecessed: Color(0xFFE0EFE8),
      accent: Color(0xFF4B997F),
      accentSoft: Color(0xFFA7DFCA),
      onAccent: Color(0xFFFFFFFF),
      ink: Color(0xFF1A342C),
      muted: Color(0xFF5A796E),
      shadowDark: Color(0xFFBEDAD0),
      shadowLight: Color(0xFFFFFFFF),
      innerHighlight: Color(0xFFFFFFFF),
      innerShadow: Color(0xFFC9E3D8),
      navSurface: Color(0xFFFAFEFC),
      danger: Color(0xFFD15868),
    ),
    // 3: Monochrome (Black & White) Clay
    ClayPalette(
      isDark: false,
      canvas: Color(0xFFEFEFEF),
      canvasAlt: Color(0xFFE3E3E6),
      surface: Color(0xFFFAFAFB),
      surfaceElevated: Color(0xFFFFFFFF),
      surfaceRecessed: Color(0xFFE4E4E7),
      accent: Color(0xFF1A1A1C),
      accentSoft: Color(0xFFB6B6BC),
      onAccent: Color(0xFFFFFFFF),
      ink: Color(0xFF141416),
      muted: Color(0xFF636369),
      shadowDark: Color(0xFFC8C8CE),
      shadowLight: Color(0xFFFFFFFF),
      innerHighlight: Color(0xFFFFFFFF),
      innerShadow: Color(0xFFD5D5DA),
      navSurface: Color(0xFFFCFCFD),
      danger: Color(0xFFB83B48),
    ),
    // 4: Kahel (Pastel Orange) Clay
    ClayPalette(
      isDark: false,
      canvas: Color(0xFFFBF0E7),
      canvasAlt: Color(0xFFF5E2D3),
      surface: Color(0xFFFFF9F4),
      surfaceElevated: Color(0xFFFFFFFF),
      surfaceRecessed: Color(0xFFF3E3D6),
      accent: Color(0xFFE8915C),
      accentSoft: Color(0xFFF7C6A3),
      onAccent: Color(0xFFFFFFFF),
      ink: Color(0xFF3B2417),
      muted: Color(0xFF8A6A57),
      shadowDark: Color(0xFFE2C7B4),
      shadowLight: Color(0xFFFFFFFF),
      innerHighlight: Color(0xFFFFFFFF),
      innerShadow: Color(0xFFECD3C1),
      navSurface: Color(0xFFFFFBF8),
      danger: Color(0xFFCE5252),
    ),
  ];

  static const _darkPalettes = [
    // 0: Velvet Lavender Clay
    ClayPalette(
      isDark: true,
      canvas: Color(0xFF1A1626),
      canvasAlt: Color(0xFF231D34),
      surface: Color(0xFF2B243E),
      surfaceElevated: Color(0xFF342C4B),
      surfaceRecessed: Color(0xFF211B30),
      accent: Color(0xFFB89AE9),
      accentSoft: Color(0xFF7D5FA9),
      onAccent: Color(0xFF1D142E),
      ink: Color(0xFFF6F2FD),
      muted: Color(0xFFB7ACD0),
      shadowDark: Color(0xFF0E0B16),
      shadowLight: Color(0xFF40365A),
      innerHighlight: Color(0xFF483D65),
      innerShadow: Color(0xFF191426),
      navSurface: Color(0xFF302845),
      danger: Color(0xFFF07B93),
    ),
    // 1: Velvet Rose Clay
    ClayPalette(
      isDark: true,
      canvas: Color(0xFF22161E),
      canvasAlt: Color(0xFF2D1D27),
      surface: Color(0xFF382431),
      surfaceElevated: Color(0xFF432C3B),
      surfaceRecessed: Color(0xFF2A1B25),
      accent: Color(0xFFF0A7C5),
      accentSoft: Color(0xFFA95C7E),
      onAccent: Color(0xFF2C1320),
      ink: Color(0xFFFDF2F6),
      muted: Color(0xFFD0AEC0),
      shadowDark: Color(0xFF120A0F),
      shadowLight: Color(0xFF513647),
      innerHighlight: Color(0xFF5B3D50),
      innerShadow: Color(0xFF22151E),
      navSurface: Color(0xFF3E2836),
      danger: Color(0xFFFF8298),
    ),
    // 2: Velvet Sage Clay
    ClayPalette(
      isDark: true,
      canvas: Color(0xFF14201C),
      canvasAlt: Color(0xFF1B2C26),
      surface: Color(0xFF243832),
      surfaceElevated: Color(0xFF2D443D),
      surfaceRecessed: Color(0xFF1B2B26),
      accent: Color(0xFF9BE0C6),
      accentSoft: Color(0xFF4E917A),
      onAccent: Color(0xFF102820),
      ink: Color(0xFFF0FBF6),
      muted: Color(0xFFA8C9BD),
      shadowDark: Color(0xFF0A120F),
      shadowLight: Color(0xFF355047),
      innerHighlight: Color(0xFF3D5C52),
      innerShadow: Color(0xFF14211D),
      navSurface: Color(0xFF283E37),
      danger: Color(0xFFF08090),
    ),
    // 3: Velvet Monochrome (Black & White) Clay
    ClayPalette(
      isDark: true,
      canvas: Color(0xFF111113),
      canvasAlt: Color(0xFF19191C),
      surface: Color(0xFF202024),
      surfaceElevated: Color(0xFF2A2A2F),
      surfaceRecessed: Color(0xFF17171A),
      accent: Color(0xFFF4F4F6),
      accentSoft: Color(0xFF8E8E96),
      onAccent: Color(0xFF121214),
      ink: Color(0xFFF5F5F7),
      muted: Color(0xFFA4A4AC),
      shadowDark: Color(0xFF050506),
      shadowLight: Color(0xFF35353C),
      innerHighlight: Color(0xFF3E3E46),
      innerShadow: Color(0xFF0D0D0F),
      navSurface: Color(0xFF242428),
      danger: Color(0xFFF0707E),
    ),
    // 4: Velvet Kahel (Pastel Orange) Clay
    ClayPalette(
      isDark: true,
      canvas: Color(0xFF221813),
      canvasAlt: Color(0xFF2C1F18),
      surface: Color(0xFF36261E),
      surfaceElevated: Color(0xFF422F25),
      surfaceRecessed: Color(0xFF291C16),
      accent: Color(0xFFF7B487),
      accentSoft: Color(0xFFB56E42),
      onAccent: Color(0xFF2A170D),
      ink: Color(0xFFFDF4EE),
      muted: Color(0xFFCFAF9B),
      shadowDark: Color(0xFF120C09),
      shadowLight: Color(0xFF4F382C),
      innerHighlight: Color(0xFF594032),
      innerShadow: Color(0xFF1E140F),
      navSurface: Color(0xFF3C2A21),
      danger: Color(0xFFF27979),
    ),
  ];

  static ClayPalette clayOf(int palette, bool darkMode) {
    final idx = palette.clamp(0, paletteNames.length - 1);
    return darkMode ? _darkPalettes[idx] : _lightPalettes[idx];
  }

  static ThemeData build(int palette, {bool darkMode = false}) {
    final idx = palette.clamp(0, paletteNames.length - 1);
    final clay = clayOf(idx, darkMode);
    final brightness = darkMode ? Brightness.dark : Brightness.light;
    final scheme = idx == 3
        ? ColorScheme(
            brightness: brightness,
            primary: clay.accent,
            onPrimary: clay.onAccent,
            secondary: clay.accentSoft,
            onSecondary: clay.ink,
            error: clay.danger,
            onError: Colors.white,
            surface: clay.surface,
            onSurface: clay.ink,
            surfaceContainerHighest: clay.surfaceRecessed,
            outline: clay.muted,
          )
        : ColorScheme.fromSeed(
            seedColor: clay.accent,
            brightness: brightness,
            primary: clay.accent,
            onPrimary: clay.onAccent,
            secondary: clay.accentSoft,
            surface: clay.surface,
            onSurface: clay.ink,
            error: clay.danger,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: clay.canvas,
      extensions: [clay],
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.1,
          height: 1.12,
          color: clay.ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
          height: 1.18,
          color: clay.ink,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: clay.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: clay.ink,
        ),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: clay.ink),
        bodySmall: TextStyle(fontSize: 12.5, height: 1.4, color: clay.muted),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: clay.ink,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: clay.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: clay.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: clay.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: clay.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: clay.shadowDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: clay.surfaceRecessed,
        hintStyle: TextStyle(color: clay.muted),
        prefixIconColor: clay.muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: clay.accent, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: clay.accent,
          foregroundColor: clay.onAccent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: clay.ink,
          side: BorderSide(
            color: clay.accent.withValues(alpha: 0.35),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: clay.accent,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: clay.surface,
        selectedColor: clay.accent,
        labelStyle: TextStyle(color: clay.ink, fontWeight: FontWeight.w600),
        secondaryLabelStyle: TextStyle(
          color: clay.onAccent,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: clay.innerHighlight.withValues(alpha: 0.7)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: clay.isDark ? clay.surfaceElevated : clay.ink,
        contentTextStyle: TextStyle(
          color: clay.isDark ? clay.ink : Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: clay.accent,
        inactiveTrackColor: clay.surfaceRecessed,
        thumbColor: clay.surfaceElevated,
        overlayColor: clay.accent.withValues(alpha: 0.16),
        trackHeight: 7,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        showValueIndicator: ShowValueIndicator.onDrag,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? clay.onAccent
              : clay.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? clay.accent
              : clay.surfaceRecessed,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: DividerThemeData(
        color: clay.shadowDark.withValues(alpha: clay.isDark ? 0.5 : 0.45),
        thickness: 1,
      ),
    );
  }
}
