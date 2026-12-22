import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeina/themes/eb_tokens.dart';

/// El-Bazar colours. The primary and secondary colours still come from the
/// server settings when they are set; the El-Bazar tokens are the fallback.
/// Text on a light colour (cyan, pink, gold) is charcoal, never white.
class IGenColorScheme {
  const IGenColorScheme._();

  static Color _onColor(Color color) => color.computeLuminance() > 0.35 ? EbColors.ink : EbColors.onInk;

  static ColorScheme scheme(bool isLight, [Color? primary, Color? secondary]) {
    final primaryColor = primary ?? EbColors.cyan;
    Color secondaryColor = secondary ?? EbColors.pink;

    if (secondaryColor.computeLuminance() < 0.5 && !isLight) {
      secondaryColor = secondaryColor.blend(Colors.white, 10);
    }

    final onPrimaryColor = _onColor(primaryColor);
    final onSecondaryColor = _onColor(secondaryColor);

    return ColorScheme(
      brightness: isLight ? Brightness.light : Brightness.dark,
      primary: primaryColor,
      onPrimary: onPrimaryColor,
      // The app uses the two containers as accent colours (borders, icons,
      // selected states) in about 100 places, so they keep their old meaning:
      // the secondary colour. The El-Bazar tints come from EbColors directly.
      primaryContainer: secondaryColor,
      onPrimaryContainer: onSecondaryColor,
      secondary: secondaryColor,
      onSecondary: onSecondaryColor,
      secondaryContainer: secondaryColor,
      onSecondaryContainer: onSecondaryColor,
      tertiary: EbColors.gold,
      onTertiary: EbColors.ink,
      tertiaryContainer: isLight ? EbColors.goldTint : EbColors.gold.withValues(alpha: .24),
      onTertiaryContainer: isLight ? EbColors.ink : const Color(0xffececec),
      error: isLight ? EbColors.danger : const Color(0xFFE5675F),
      onError: EbColors.onInk,
      // Kept as the "success" colour the app already uses errorContainer for.
      errorContainer: const Color(0xFF1E7B45),
      onErrorContainer: EbColors.onInk,
      surface: isLight ? EbColors.ground : const Color(0xFF1C1B1A),
      onSurface: isLight ? EbColors.ink : const Color(0xffececec),
      surfaceContainerLowest: isLight ? EbColors.ground : const Color(0xFF161514),
      surfaceContainerLow: isLight ? EbColors.ivory : const Color(0xFF232120),
      surfaceContainer: isLight ? EbColors.ivory : const Color(0xFF282625),
      surfaceContainerHigh: isLight ? EbColors.navOpen : const Color(0xFF2E2C2A),
      surfaceContainerHighest: isLight ? EbColors.line : const Color(0xFF353331),
      onSurfaceVariant: isLight ? EbColors.inkSoft : const Color(0xffbdb8b4),
      outline: isLight ? EbColors.controlLine : const Color(0xff8b8683),
      // The app uses outlineVariant for secondary text and icons, so it stays dark.
      outlineVariant: isLight ? EbColors.inkSoft : const Color(0xFF9A9591),
      shadow: const Color(0xff000000),
      scrim: const Color(0xff000000),
      inverseSurface: isLight ? EbColors.ink : EbColors.ground,
      onInverseSurface: isLight ? EbColors.onInk : EbColors.ink,
      inversePrimary: primaryColor,
      // Some widgets paint with surfaceTint (the round campaign tab), so it stays a real colour.
      surfaceTint: isLight ? EbColors.ground : const Color(0xff000000),
    );
  }
}
