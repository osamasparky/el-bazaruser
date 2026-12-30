import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.path = ''});
  final String? path;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text.rich(
          TextSpan(
            text: '404\n',
            style: context.textTheme.displayMedium,
            children: [
              TextSpan(
                text: path,
                style: context.textTheme.titleLarge?.copyWith(color: context.colors.error),
              ),
              TextSpan(
                text: ' ${TR.current.page_not_found}',
                style: context.textTheme.titleLarge,
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
