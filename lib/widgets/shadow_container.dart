import 'package:zeina/main.export.dart';
import 'package:material_ui/material_ui.dart';

class ShadowContainer extends StatelessWidget {
  const ShadowContainer({
    required this.child,
    this.blurRadius,
    this.color,
    this.shadowColors,
    this.height,
    this.width,
    this.offset,
    this.padding,
    this.margin,
    super.key,
  });
  final double? blurRadius;
  final Color? color;
  final Color? shadowColors;
  final Offset? offset;
  final Widget child;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? context.colors.surface,
        // El-Bazar: a thin line, no shadow, unless a caller asks for one.
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.surfaceContainerHighest),
        boxShadow: blurRadius == null && shadowColors == null
            ? null
            : [
                BoxShadow(
                  blurRadius: blurRadius ?? 5,
                  color: shadowColors ?? context.colors.secondaryContainer.withValues(alpha: 0.1),
                  offset: offset ?? Offset.zero,
                ),
              ],
      ),
      child: child,
    );
  }
}
