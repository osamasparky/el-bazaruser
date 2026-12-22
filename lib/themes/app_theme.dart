import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/themes/colors_scheme.dart';
import 'package:zeina/themes/eb_tokens.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final appThemeProvider = Provider.autoDispose<AppTheme>((ref) {
  final config = ref.watch(settingsProvider.select((value) => value?.settings));

  return AppTheme(config?.primaryColor, config?.secondaryColor);
});

class AppTheme {
  AppTheme(this.primaryColor, this.secondaryColor);

  final Color? primaryColor;
  final Color? secondaryColor;

  ThemeData theme(bool isLight) => _mainTheme(isLight).copyWith(
        snackBarTheme: _snackBarTheme(isLight),
        filledButtonTheme: _filledButtonTheme(isLight),
      );

  FilledButtonThemeData _filledButtonTheme(bool isLight) {
    return FilledButtonThemeData(
      style: _mainTheme(isLight).filledButtonTheme.style?.copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.isDisabled) {
            return _color(isLight).onSurface.withValues(alpha: 0.12);
          }
          return null;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.isDisabled) {
            return _color(isLight).onSurface.withValues(alpha: 0.5);
          }
          return null;
        }),
      ),
    );
  }

  SnackBarThemeData _snackBarTheme(bool isLight) {
    return SnackBarThemeData(
      backgroundColor: isLight ? EbColors.ink : EbColors.ground,
      contentTextStyle: _ThemeFlex.textTheme.bodyMedium?.copyWith(
        color: isLight ? EbColors.onInk : EbColors.ink,
      ),
      actionTextColor: isLight ? EbColors.cyan : EbColors.ink,
    );
  }

  ThemeData _mainTheme(bool isLight) {
    final flex = _ThemeFlex(primaryColor, secondaryColor);
    return isLight ? flex.lightTheme : flex.darkTheme;
  }

  ColorScheme _color(bool isLight) => IGenColorScheme.scheme(isLight, primaryColor, secondaryColor);
}

/// El-Bazar look: Cairo, pill buttons 50px high, fields with radius 16,
/// cards with radius 22, a thin line and no shadow, white surfaces.
class _ThemeFlex {
  _ThemeFlex(this.primaryColor, this.secondaryColor);

  final Color? primaryColor;
  final Color? secondaryColor;

  static FlexSubThemesData _subTheme(bool isLight) {
    return FlexSubThemesData(
      blendOnLevel: 0,
      blendOnColors: false,
      useMaterial3Typography: true,
      useM2StyleDividerInM3: true,
      thinBorderWidth: 1,
      thickBorderWidth: 1.5,
      splashType: FlexSplashType.inkSparkle,
      defaultRadius: EbRadius.md,
      buttonMinSize: const Size(64, 50),
      filledButtonRadius: EbRadius.pill,
      elevatedButtonRadius: EbRadius.pill,
      elevatedButtonElevation: 0,
      outlinedButtonRadius: EbRadius.pill,
      outlinedButtonSchemeColor: SchemeColor.onSurface,
      outlinedButtonOutlineSchemeColor: SchemeColor.primary,
      outlinedButtonBorderWidth: 2,
      outlinedButtonPressedBorderWidth: 2,
      textButtonRadius: EbRadius.pill,
      textButtonSchemeColor: SchemeColor.onSurface,
      toggleButtonsRadius: EbRadius.pill,
      segmentedButtonRadius: EbRadius.pill,
      inputDecoratorRadius: EbRadius.md,
      inputDecoratorBorderType: FlexInputBorderType.outline,
      inputDecoratorIsFilled: false,
      inputDecoratorUnfocusedHasBorder: true,
      inputDecoratorUnfocusedBorderIsColored: false,
      inputDecoratorBorderWidth: 1,
      inputDecoratorFocusedBorderWidth: 2,
      cardRadius: EbRadius.lg,
      cardElevation: 0,
      cardBorderSchemeColor: SchemeColor.surfaceContainerHighest,
      cardBorderWidth: 1,
      chipRadius: EbRadius.pill,
      fabUseShape: true,
      fabRadius: EbRadius.pill,
      popupMenuRadius: EbRadius.md,
      popupMenuElevation: 2.0,
      dialogRadius: EbRadius.lg,
      dialogElevation: 0,
      bottomSheetRadius: EbRadius.lg,
      bottomSheetElevation: 0,
      snackBarRadius: EbRadius.md,
      snackBarElevation: 0,
      alignedDropdown: true,
      useInputDecoratorThemeInDialogs: true,
      tabBarIndicatorWeight: 2,
      tabBarDividerColor: const Color(0x00000000),
      drawerIndicatorSchemeColor: SchemeColor.primary,
      drawerIndicatorOpacity: 1,
      drawerSelectedItemSchemeColor: SchemeColor.onPrimary,
      appBarBackgroundSchemeColor: SchemeColor.surface,
      appBarForegroundSchemeColor: SchemeColor.onSurface,
      appBarScrolledUnderElevation: 0,
      bottomNavigationBarElevation: 0,
      bottomNavigationBarShowUnselectedLabels: true,
      navigationBarElevation: 0,
      navigationBarIndicatorSchemeColor: SchemeColor.primary,
      navigationBarIndicatorOpacity: 1,
      navigationBarSelectedIconSchemeColor: SchemeColor.onPrimary,
      navigationBarSelectedLabelSchemeColor: SchemeColor.onSurface,
      navigationBarUnselectedIconSchemeColor: SchemeColor.onSurface,
      navigationBarUnselectedLabelSchemeColor: SchemeColor.onSurfaceVariant,
      navigationBarLabelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    );
  }

  ThemeData get lightTheme => FlexThemeData.light(
        colorScheme: IGenColorScheme.scheme(true, primaryColor, secondaryColor),
        surfaceMode: FlexSurfaceMode.level,
        blendLevel: 0,
        scaffoldBackground: EbColors.ground,
        appBarElevation: 0,
        bottomAppBarElevation: 0,
        tooltipsMatchBackground: true,
        subThemesData: _subTheme(true),
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
        useMaterial3: true,
        swapLegacyOnMaterial3: true,
        fontFamily: _fontFamily,
        textTheme: textTheme,
        primaryTextTheme: textTheme,
      );

  ThemeData get darkTheme => FlexThemeData.dark(
        colorScheme: IGenColorScheme.scheme(false, primaryColor, secondaryColor),
        surfaceMode: FlexSurfaceMode.level,
        blendLevel: 0,
        appBarElevation: 0,
        bottomAppBarElevation: 0,
        tooltipsMatchBackground: true,
        subThemesData: _subTheme(false),
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
        useMaterial3: true,
        swapLegacyOnMaterial3: true,
        fontFamily: _fontFamily,
        textTheme: textTheme,
        primaryTextTheme: textTheme,
      );

  /// Cairo carries Arabic and Latin. No letter spacing anywhere: it breaks
  /// joined Arabic letters.
  static final TextStyle _font = GoogleFonts.cairo();
  static String? get _fontFamily => _font.fontFamily;

  static TextTheme textTheme = TextTheme(
    displayLarge: _font.copyWith(fontSize: 57, fontWeight: FontWeight.w700, height: 1.25),
    displayMedium: _font.copyWith(fontSize: 45, fontWeight: FontWeight.w700, height: 1.25),
    displaySmall: _font.copyWith(fontSize: 36, fontWeight: FontWeight.w700, height: 1.3),
    headlineLarge: _font.copyWith(fontSize: 32, fontWeight: FontWeight.w700, height: 1.3),
    headlineMedium: _font.copyWith(fontSize: 28, fontWeight: FontWeight.w700, height: 1.3),
    headlineSmall: _font.copyWith(fontSize: 24, fontWeight: FontWeight.w700, height: 1.35),
    titleLarge: _font.copyWith(fontSize: 20, fontWeight: FontWeight.w700, height: 1.4),
    titleMedium: _font.copyWith(fontSize: 16, fontWeight: FontWeight.w600, height: 1.45),
    titleSmall: _font.copyWith(fontSize: 14, fontWeight: FontWeight.w600, height: 1.45),
    bodyLarge: _font.copyWith(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6),
    bodyMedium: _font.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.6),
    bodySmall: _font.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.5),
    labelLarge: _font.copyWith(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
    labelMedium: _font.copyWith(fontSize: 13, fontWeight: FontWeight.w600, height: 1.3),
    labelSmall: _font.copyWith(fontSize: 11, fontWeight: FontWeight.w500, height: 1.3),
  );
}
