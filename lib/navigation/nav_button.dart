import 'package:badges/badges.dart' as badges;
import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'nav_destination.dart';

/// One tab of the bottom bar, El-Bazar style: the selected icon sits in a
/// primary pill, labels in the theme font, the campaign tab is a round
/// primary button. Text and icons on the primary colour use onPrimary.
class NavButton extends HookWidget {
  const NavButton({
    super.key,
    required this.destination,
    required this.index,
    required this.onPressed,
    required this.selectedIndex,
    required this.count,
  });

  final KNavDestination destination;
  final int index;
  final int selectedIndex;
  final void Function()? onPressed;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = selectedIndex == index;

    if (destination.focused) {
      return Semantics(
        button: true,
        label: destination.text,
        child: Center(
          child: Material(
            color: colors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(
                dimension: 52,
                child: Icon(destination.icon, color: colors.onPrimary, size: 26),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: destination.text,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            badges.Badge(
              showBadge: index == 3 && count > 0,
              position: badges.BadgePosition.topEnd(top: -6, end: -4),
              badgeStyle: badges.BadgeStyle(
                badgeColor: colors.secondary,
                padding: const EdgeInsets.all(5),
              ),
              badgeContent: Text(
                count.toString(),
                style: context.textTheme.labelSmall!.copyWith(
                  color: colors.onSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56,
                height: 32,
                decoration: BoxDecoration(
                  color: selected ? colors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 24,
                  color: selected ? colors.onPrimary : colors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              destination.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelMedium!.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? colors.onSurface : colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
