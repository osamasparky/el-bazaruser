import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';

/// Light / dark switch in the drawer: the sun turns into a moon.
///
/// It was a Rive animation; the Rive engine added ~7MB to the app on every phone
/// for this one icon.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({
    super.key,
    required this.onTap,
    required this.size,
  });

  final Function() onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return SizedBox.square(
      dimension: size,
      child: InkResponse(
        onTap: onTap,
        radius: size * .6,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => RotationTransition(
            turns: Tween(begin: .75, end: 1.0).animate(anim),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: Icon(
            dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            key: ValueKey(dark),
            size: size * .7,
            color: dark ? context.colors.onSurface : const Color(0xFFF5B000),
          ),
        ),
      ),
    );
  }
}
