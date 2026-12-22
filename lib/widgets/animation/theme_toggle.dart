import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class ThemeToggle extends StatefulWidget {
  const ThemeToggle({
    super.key,
    required this.onTap,
    required this.size,
  });

  final Function() onTap;
  final double size;

  @override
  State<ThemeToggle> createState() => _ThemeToggleState();
}

class _ThemeToggleState extends State<ThemeToggle> {
  File? _file;
  RiveWidgetController? _controller;
  TriggerInput? _trigger;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final file = await File.asset('assets/rive/theme.riv', riveFactory: Factory.rive);
    if (file == null) return;
    if (!mounted) {
      file.dispose();
      return;
    }
    final controller = RiveWidgetController(
      file,
      stateMachineSelector: StateMachineSelector.byName('theme'),
    );
    final sm = controller.stateMachine;
    // ignore: deprecated_member_use
    final trigger = sm.trigger('toggleTheme') ?? (sm.inputAt(1) as TriggerInput?);
    if (context.isDark) trigger?.fire();
    setState(() {
      _file = file;
      _controller = controller;
      _trigger = trigger;
    });
  }

  @override
  void dispose() {
    _trigger?.dispose();
    _controller?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return SizedBox.square(
      dimension: widget.size,
      child: GestureDetector(
        onTap: () {
          widget.onTap();
          _trigger?.fire();
        },
        child: controller == null
            ? const Icon(Icons.light_mode_rounded)
            : RiveWidget(controller: controller),
      ),
    );
  }
}
