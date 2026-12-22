import 'package:material_ui/material_ui.dart';

class KNavDestination {
  KNavDestination({
    required this.text,
    required this.icon,
    required this.selectedIcon,
    this.focused = false,
    this.isDrawerButton = false,
  });

  final bool focused;
  final IconData icon;
  final bool isDrawerButton;
  final IconData selectedIcon;
  final String text;
}
