import 'package:zeina/_core/_core.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

class CategoriesProductLoading extends StatelessWidget {
  const CategoriesProductLoading({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(
          onPressed: () => context.pop(),
        ),
        title: Text(context.tr.products),
      ),
      body: Padding(
        padding: defaultPadding.copyWith(top: 10),
        child: MasonryGridView.builder(
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          itemCount: 10,
          gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemBuilder: (context, index) {
            return KShimmer.card(height: 200);
          },
        ),
      ),
    );
  }
}
