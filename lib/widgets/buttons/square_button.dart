import 'package:zeina/_core/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart';

class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    this.onPressed,
    required this.child,
    this.margin,
    this.padding,
    this.iconColor,
  });
  const SquareButton.backButton({super.key, this.onPressed, this.padding, this.iconColor})
      : child = const Icon(Icons.arrow_back_rounded),
        margin = const EdgeInsetsDirectional.only(start: 8, top: 4, bottom: 4);

  final Function()? onPressed;
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? const EdgeInsets.all(8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          // El-Bazar: plain icon buttons, at least 44px to tap.
          minimumSize: const Size.square(44),
          backgroundColor: Colors.transparent,
          foregroundColor: iconColor ?? context.colors.onSurface,
          shadowColor: Colors.transparent,
          elevation: 0,
          padding: padding ?? const EdgeInsets.all(0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: context.textTheme.bodyLarge,
        ),
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}
