import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Theme-aware color palette. Colors lerp between light and dark so every
/// screen animates smoothly when the theme changes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.pageMuted,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceAlt2,
    required this.border,
    required this.divider,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryStrong,
    required this.onPrimary,
    required this.primarySoft,
    required this.navSurface,
    required this.successBg,
    required this.successText,
    required this.warningBg,
    required this.warningText,
    required this.dangerBg,
    required this.dangerText,
    required this.infoBg,
    required this.infoText,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  final Color background;
  final Color pageMuted;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceAlt2;
  final Color border;
  final Color divider;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryStrong;
  final Color onPrimary;
  final Color primarySoft;
  final Color navSurface;
  final Color successBg;
  final Color successText;
  final Color warningBg;
  final Color warningText;
  final Color dangerBg;
  final Color dangerText;
  final Color infoBg;
  final Color infoText;
  final Color skeletonBase;
  final Color skeletonHighlight;

  static const AppPalette light = AppPalette(
    background: Color(0xFFFFFFFF),
    pageMuted: Color(0xFFF6F8FC),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color.fromARGB(54, 241, 245, 249),
    surfaceAlt2: Color(0xFFF8FAFC),
    border: Color(0xFFE5EAF2),
    divider: Color(0xFFEEEEEE),
    text: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    textMuted: Color(0xFF94A3B8),
    primary: Color(0xFF2563EB),
    primaryStrong: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFEFF6FF),
    navSurface: Color(0xFFFFFFFF),
    successBg: Color(0xFFE8F8EF),
    successText: Color(0xFF15803D),
    warningBg: Color(0xFFFEF3C7),
    warningText: Color(0xFF92400E),
    dangerBg: Color(0xFFFDECEC),
    dangerText: Color(0xFFB91C1C),
    infoBg: Color(0xFFE8F0FE),
    infoText: Color(0xFF4338CA),
    skeletonBase: Color(0xFFE6EAF0),
    skeletonHighlight: Color(0xFFF6F8FB),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0B1020),
    pageMuted: Color(0xFF0B1020),
    surface: Color(0xFF131D35),
    surfaceAlt: Color(0xFF1D2A47),
    surfaceAlt2: Color(0xFF17233D),
    border: Color(0xFF263553),
    divider: Color(0xFF22304D),
    text: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFA8B6CC),
    textMuted: Color(0xFF7F90AB),
    primary: Color(0xFF60A5FA),
    primaryStrong: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFF1B2B50),
    navSurface: Color(0xFF0F182C),
    successBg: Color(0xFF123326),
    successText: Color(0xFF4ADE80),
    warningBg: Color(0xFF3A2B0A),
    warningText: Color(0xFFFBBF24),
    dangerBg: Color(0xFF3A1820),
    dangerText: Color(0xFFF87171),
    infoBg: Color(0xFF14274A),
    infoText: Color(0xFFA5B4FC),
    skeletonBase: Color(0xFF1B2843),
    skeletonHighlight: Color(0xFF253656),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? pageMuted,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceAlt2,
    Color? border,
    Color? divider,
    Color? text,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryStrong,
    Color? onPrimary,
    Color? primarySoft,
    Color? navSurface,
    Color? successBg,
    Color? successText,
    Color? warningBg,
    Color? warningText,
    Color? dangerBg,
    Color? dangerText,
    Color? infoBg,
    Color? infoText,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AppPalette(
      background: background ?? this.background,
      pageMuted: pageMuted ?? this.pageMuted,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceAlt2: surfaceAlt2 ?? this.surfaceAlt2,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primaryStrong: primaryStrong ?? this.primaryStrong,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      navSurface: navSurface ?? this.navSurface,
      successBg: successBg ?? this.successBg,
      successText: successText ?? this.successText,
      warningBg: warningBg ?? this.warningBg,
      warningText: warningText ?? this.warningText,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerText: dangerText ?? this.dangerText,
      infoBg: infoBg ?? this.infoBg,
      infoText: infoText ?? this.infoText,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppPalette(
      background: mix(background, other.background),
      pageMuted: mix(pageMuted, other.pageMuted),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      surfaceAlt2: mix(surfaceAlt2, other.surfaceAlt2),
      border: mix(border, other.border),
      divider: mix(divider, other.divider),
      text: mix(text, other.text),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      primary: mix(primary, other.primary),
      primaryStrong: mix(primaryStrong, other.primaryStrong),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      navSurface: mix(navSurface, other.navSurface),
      successBg: mix(successBg, other.successBg),
      successText: mix(successText, other.successText),
      warningBg: mix(warningBg, other.warningBg),
      warningText: mix(warningText, other.warningText),
      dangerBg: mix(dangerBg, other.dangerBg),
      dangerText: mix(dangerText, other.dangerText),
      infoBg: mix(infoBg, other.infoBg),
      infoText: mix(infoText, other.infoText),
      skeletonBase: mix(skeletonBase, other.skeletonBase),
      skeletonHighlight: mix(skeletonHighlight, other.skeletonHighlight),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  AppTheme._();

  static const Duration animationDuration = Duration(milliseconds: 480);
  static const Curve animationCurve = Curves.easeInOutCubic;

  static ThemeData get light => _build(Brightness.light, AppPalette.light);
  static ThemeData get dark => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: brightness,
        ).copyWith(
          primary: p.primaryStrong,
          onPrimary: Colors.white,
          secondary: const Color(0xFF06B6D4),
          onSecondary: Colors.white,
          surface: p.surface,
          onSurface: p.text,
          error: const Color(0xFFEF4444),
          onError: Colors.white,
        );
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      extensions: [p],
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: p.border),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: p.text,
        displayColor: p.text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: p.text,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: p.text),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: p.divider),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: p.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(color: p.textSecondary, fontSize: 14),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: p.text, fontSize: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceAlt,
        hintStyle: TextStyle(color: p.textMuted),
        labelStyle: TextStyle(color: p.textSecondary),
        prefixIconColor: p.textSecondary,
        suffixIconColor: p.textSecondary,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
      ),
      iconTheme: IconThemeData(color: p.textSecondary),
      listTileTheme: ListTileThemeData(
        textColor: p.text,
        iconColor: p.textSecondary,
        subtitleTextStyle: TextStyle(color: p.textSecondary, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0F172A),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primaryStrong,
          foregroundColor: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primaryStrong,
          foregroundColor: Colors.white,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.primary),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.text,
          side: BorderSide(color: p.border),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: 0.30),
        selectionHandleColor: p.primary,
      ),
      dividerColor: p.divider,
      disabledColor: p.textMuted,
    );
  }
}
