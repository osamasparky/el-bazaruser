import 'package:zeina/_core/common/popup_ads.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/categories/controller/category_ctrl.dart';
import 'package:zeina/feature/categories/view/local/categories_product_loading.dart';
import 'package:zeina/feature/products/view/local/product_card.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class CategoriesProductsView extends HookConsumerWidget {
  const CategoriesProductsView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryData = ref.watch(categoryCtrlProvider(id));
    final categoryCtrl = useCallback(() => ref.read(categoryCtrlProvider(id).notifier));

    return PopupAdGate(
      place: 'category',
      target: id,
      child: categoryData.when(
        error: ErrorView.withScaffold,
        loading: () => const CategoriesProductLoading(),
        data: (details) {
          final category = details.category;
          final products = details.products;
          return Scaffold(
            appBar: KAppBar(
              leading: SquareButton.backButton(
                onPressed: () => context.pop(),
              ),
              title: Text(category.name),
            ),
            body: Padding(
              padding: defaultPadding,
              child: products.isEmpty
                  ? const Center(child: NoItemsAnimation())
                  : RefreshIndicator(
                      onRefresh: () => categoryCtrl().reload(),
                      child: MGridViewWithFooter(
                        physics: defaultScrollPhysics,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        itemCount: products.length,
                        crossAxisCount: context.onMobile ? 2 : 4,
                        pagination: products.pagination,
                        onPrevious: () => categoryCtrl().handlePagination(false),
                        onNext: () => categoryCtrl().handlePagination(true),
                        builder: (context, index) {
                          return ProductCard(
                            product: products[index],
                            type: 'category',
                          );
                        },
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
