import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central Material 3 theme. A deep oxblood/crimson brand with a warm gold
/// accent, an editorial serif for display type, and a geometric sans for
/// everything else — premium butcher-shop rather than generic delivery app.
class AppTheme {
  AppTheme._();

  // Brand palette.
  static const Color crimson = Color(0xFFB3122E);
  static const Color ember = Color(0xFFE5483B);
  static const Color oxblood = Color(0xFF5E0B1A);
  static const Color gold = Color(0xFFD4A94E);
  static const Color goldLight = Color(0xFFF1D79A);
  static const Color ink = Color(0xFF140C0E);

  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFB26A00);
  static const Color star = Color(0xFFF5A623);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: crimson,
      brightness: Brightness.light,
    ).copyWith(
      primary: crimson,
      onPrimary: Colors.white,
      secondary: const Color(0xFF8A6A22),
      tertiary: gold,
      surface: const Color(0xFFFBF7F4),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF6F0EC),
      surfaceContainer: const Color(0xFFF1E9E4),
      surfaceContainerHigh: const Color(0xFFEBE2DC),
      surfaceContainerHighest: const Color(0xFFE5DBD4),
    );
    return _base(scheme, AppPalette.light);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: crimson,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFFF5A5F),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFF5E0B1A),
      onPrimaryContainer: const Color(0xFFFFDAD8),
      secondary: goldLight,
      tertiary: gold,
      surface: const Color(0xFF120D0E),
      surfaceContainerLowest: const Color(0xFF0C0809),
      surfaceContainerLow: const Color(0xFF1B1416),
      surfaceContainer: const Color(0xFF211A1C),
      surfaceContainerHigh: const Color(0xFF2A2224),
      surfaceContainerHighest: const Color(0xFF342B2D),
    );
    return _base(scheme, AppPalette.dark);
  }

  static ThemeData _base(ColorScheme scheme, AppPalette palette) {
    // GoogleFonts text themes are based on Typography.black, which hardcodes
    // dark-on-light colors regardless of brightness. Re-apply colorScheme
    // colors so dark mode doesn't render dark-on-dark text.
    // Seed with Material 3 geometry so component themes (app bar, buttons,
    // chips, dialogs) get real font sizes, not the 14px fallback.
    final geometry = Typography.englishLike2021;
    final body = GoogleFonts.manropeTextTheme(geometry);
    final display = GoogleFonts.playfairDisplayTextTheme(geometry);
    final textTheme = body
        .copyWith(
          displayLarge: display.displayLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -1),
          displayMedium: display.displayMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.8),
          displaySmall: display.displaySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
          headlineLarge: display.headlineLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
          headlineMedium: display.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
          headlineSmall: display.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
          titleLarge: body.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
          titleMedium: body.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.1),
          titleSmall: body.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          labelLarge: body.labelLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final radius14 = BorderRadius.circular(AppRadii.md);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: [palette],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0.5,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: palette.hairline),
        ),
        // Vertical-only so stacked cards get an 8px gap while their edges
        // stay aligned with the page padding.
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
        side: BorderSide(color: palette.hairline),
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: scheme.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius14),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: radius14),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerLowest,
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
          side: BorderSide(color: palette.hairline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        prefixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: palette.hairline)),
        enabledBorder: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: palette.hairline)),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius14,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: scheme.error)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        titleTextStyle: textTheme.headlineSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.primary : null,
        ),
      ),
      dividerTheme: DividerThemeData(color: palette.hairline, thickness: 1),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: radius14),
        iconColor: scheme.onSurfaceVariant,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      visualDensity: VisualDensity.standard,
    );
  }
}

/// Theme-dependent decorative tokens (gradients, glass, shadows) that
/// [ColorScheme] has no slot for. Read with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brandGradient,
    required this.goldGradient,
    required this.heroScrim,
    required this.glassTint,
    required this.glassBorder,
    required this.hairline,
    required this.shadowColor,
    required this.glowColor,
  });

  final Gradient brandGradient;
  final Gradient goldGradient;
  final Gradient heroScrim;
  final Color glassTint;
  final Color glassBorder;
  final Color hairline;
  final Color shadowColor;
  final Color glowColor;

  static const _brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppTheme.ember, AppTheme.crimson, AppTheme.oxblood],
    stops: [0, 0.55, 1],
  );

  static const _gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppTheme.goldLight, AppTheme.gold, Color(0xFFA8802F)],
  );

  static const _scrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x33000000), Color(0x00000000), Color(0xCC0C0607)],
    stops: [0, 0.4, 1],
  );

  static const light = AppPalette(
    brandGradient: _brand,
    goldGradient: _gold,
    heroScrim: _scrim,
    glassTint: Color(0xB8FFFFFF),
    glassBorder: Color(0x66FFFFFF),
    hairline: Color(0x14140C0E),
    shadowColor: Color(0x1F5E0B1A),
    glowColor: Color(0x55B3122E),
  );

  static const dark = AppPalette(
    brandGradient: _brand,
    goldGradient: _gold,
    heroScrim: _scrim,
    glassTint: Color(0x8C1B1416),
    glassBorder: Color(0x22FFFFFF),
    hairline: Color(0x1AFFFFFF),
    shadowColor: Color(0x66000000),
    glowColor: Color(0x66E5483B),
  );

  /// Soft, layered "floating" shadow used by cards and panels.
  List<BoxShadow> get softShadow => [
        BoxShadow(color: shadowColor, blurRadius: 24, offset: const Offset(0, 12), spreadRadius: -6),
        BoxShadow(color: shadowColor.withValues(alpha: shadowColor.a * 0.5), blurRadius: 6, offset: const Offset(0, 2)),
      ];

  /// Colored glow under brand-gradient surfaces (CTA, cart bar).
  List<BoxShadow> get glow => [
        BoxShadow(color: glowColor, blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -4),
      ];

  @override
  AppPalette copyWith({
    Gradient? brandGradient,
    Gradient? goldGradient,
    Gradient? heroScrim,
    Color? glassTint,
    Color? glassBorder,
    Color? hairline,
    Color? shadowColor,
    Color? glowColor,
  }) {
    return AppPalette(
      brandGradient: brandGradient ?? this.brandGradient,
      goldGradient: goldGradient ?? this.goldGradient,
      heroScrim: heroScrim ?? this.heroScrim,
      glassTint: glassTint ?? this.glassTint,
      glassBorder: glassBorder ?? this.glassBorder,
      hairline: hairline ?? this.hairline,
      shadowColor: shadowColor ?? this.shadowColor,
      glowColor: glowColor ?? this.glowColor,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      brandGradient: Gradient.lerp(brandGradient, other.brandGradient, t)!,
      goldGradient: Gradient.lerp(goldGradient, other.goldGradient, t)!,
      heroScrim: Gradient.lerp(heroScrim, other.heroScrim, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      glowColor: Color.lerp(glowColor, other.glowColor, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// Consistent spacing scale used across screens instead of magic numbers.
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Corner-radius scale.
class AppRadii {
  AppRadii._();
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}

/// Motion tokens. Everything animated goes through these so timing feels
/// like one system, and so OS-level "reduce motion" is honoured everywhere.
class AppMotion {
  AppMotion._();
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 560);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1);
  static const Curve gentle = Curves.easeInOutCubicEmphasized;

  /// True when the user asked the OS to minimise animation.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
