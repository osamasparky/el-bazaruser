import 'package:zeina/_core/_core.dart';
import 'package:zeina/themes/eb_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// U-Splash: ivory ground, the El-Bazar logo, a small loader and the two
/// brand rings at the bottom.
class SplashView extends ConsumerWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.isDark ? context.colors.surface : EbColors.ivory,
      body: Stack(
        children: [
          const Positioned(
            left: -40,
            bottom: -110,
            child: _Ring(color: EbColors.cyan, size: 250),
          ),
          const Positioned(
            right: -30,
            bottom: -130,
            child: _Ring(color: EbColors.pink, size: 230),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: AppDefaults.appName,
                  image: true,
                  child: Image.asset(
                    context.isDark ? Assets.logo.logoDark.path : Assets.logo.logoWhite.path,
                    width: 170,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: context.colors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 30),
      ),
    );
  }
}
