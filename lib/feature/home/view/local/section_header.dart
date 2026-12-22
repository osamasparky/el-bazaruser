import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';

/// Section title with an underlined "see all" link (El-Bazar U-Home).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.onTrailingTap,
    this.trailing,
  });

  final String title;
  final String? trailing;
  final Function()? onTrailingTap;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(
          onPressed: onTrailingTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            foregroundColor: context.colors.onSurface,
          ),
          child: Text(
            trailing ?? context.tr.all,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: context.colors.primary,
              decorationThickness: 2,
            ),
          ),
        ),
      ],
    );
  }
}
