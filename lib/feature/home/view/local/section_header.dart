import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';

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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: context.textTheme.titleLarge,
        ),
        TextButton(
          onPressed: onTrailingTap,
          child: Text(
            trailing ?? context.tr.all,
            style: TextStyle(
              decorationColor: context.colors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
