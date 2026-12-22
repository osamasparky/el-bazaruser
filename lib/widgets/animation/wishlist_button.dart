import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class WishlistButton extends StatefulWidget {
  const WishlistButton({
    super.key,
    required this.onButtonTap,
    required this.buttonDimension,
    required this.onWishlist,
  });

  final Function() onButtonTap;
  final double buttonDimension;
  final bool onWishlist;

  @override
  State<WishlistButton> createState() => _WishlistButtonState();
}

class _WishlistButtonState extends State<WishlistButton> {
  File? _file;
  RiveWidgetController? _controller;
  BooleanInput? _pressInput;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final file = await File.asset('assets/rive/favorite.riv', riveFactory: Factory.rive);
    if (file == null) return;
    if (!mounted) {
      file.dispose();
      return;
    }
    final RiveWidgetController controller;
    try {
      controller = RiveWidgetController(
        file,
        artboardSelector: ArtboardSelector.byName('favorite V2'),
        stateMachineSelector: StateMachineSelector.byName('State Machine 1'),
      );
    } catch (_) {
      file.dispose();
      return;
    }
    setState(() {
      _file = file;
      _controller = controller;
      // ignore: deprecated_member_use
      _pressInput = controller.stateMachine.boolean('status');
    });
  }

  @override
  void dispose() {
    _pressInput?.dispose();
    _controller?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return SizedBox.square(
      dimension: widget.buttonDimension,
      child: GestureDetector(
        onTap: () {
          widget.onButtonTap();
          final input = _pressInput;
          if (input != null) input.value = !input.value;
        },
        child: controller == null
            ? const Icon(Icons.favorite_rounded)
            : RiveWidget(controller: controller),
      ),
    );
  }
}
