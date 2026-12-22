import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/flash_deals/view/flash_product_card.dart';
import 'package:zeina/models/product/product_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class FlashDealView extends HookConsumerWidget {
  const FlashDealView({
    super.key,
    required this.products,
  });

  final List<ProductsData> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 160,
      child: MasonryGridView.count(
        clipBehavior: Clip.none,
        crossAxisCount: 1,
        physics: defaultScrollPhysics,
        scrollDirection: Axis.horizontal,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        itemCount: products.length,
        itemBuilder: (BuildContext context, int index) {
          return FlashProductCard(product: products[index]);
        },
      ),
    );
  }
}
