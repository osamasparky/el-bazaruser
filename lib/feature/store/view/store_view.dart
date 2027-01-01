import 'package:zeina/_core/common/popup_ads.dart';
import 'package:zeina/feature/cart/controller/carts_ctrl.dart';
import 'package:zeina/feature/safety/repository/safety_repo.dart';
import 'package:zeina/feature/safety/view/safety_menu.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/products/view/local/product_card.dart';
import 'package:zeina/feature/store/controller/shop_ctrl.dart';
import 'package:zeina/feature/store/view/local/store_header.dart';
import 'package:zeina/feature/store/view/local/store_links_kit.dart';
import 'package:zeina/feature/store/view/local/store_loader.dart';
import 'package:zeina/feature/store/view/local/store_sheets.dart';
import 'package:zeina/main.export.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/themes/eb_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../products/view/local/digital_product_card.dart';

class StoreView extends HookConsumerWidget {
  const StoreView(this.storeId, {super.key});

  final String storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeDetails = ref.watch(storeDetailsCtrlProvider(storeId));
    final storeCtrl = useCallback(() => ref.read(storeDetailsCtrlProvider(storeId).notifier));
    final showDigital = ref.watch(settingsProvider.select((s) => s?.settings.digitalProducts)) ?? false;
    final tabCtrl = useTabController(initialLength: showDigital ? 2 : 1, keys: [showDigital]);
    final tr = context.tr;
    return PopupAdGate(
      place: 'shop',
      target: storeId,
      child: storeDetails.when(
        loading: () => const StoreLoading(),
        error: (e, s) => ErrorView.reload(
          e,
          s,
          () => ref.refresh(storeDetailsCtrlProvider(storeId)),
        ),
        data: (storeData) => Scaffold(
          appBar: KAppBar(
            leading: SquareButton.backButton(
              onPressed: () => context.pop(),
            ),
            title: Text(tr.store),
            actions: [
              IconButton(
                tooltip: tr.links_share,
                onPressed: () => storeData.store.publicUrl == null
                    ? SharePlus.instance.share(ShareParams(uri: Uri.parse(storeData.store.link)))
                    : showCodeSheet(context, storeData.store),
                icon: StoreIcon('share', color: context.colors.onSurface),
              ),
              const _CartButton(),
              SafetyMenu(target: SafetyTarget.seller, id: storeData.store.storeId),
            ],
          ),
          body: Padding(
            padding: defaultPadding,
            child: NestedScrollView(
              physics: defaultScrollPhysics,
              headerSliverBuilder: (context, _) => [
                SliverToBoxAdapter(
                  child: StoreHeader(
                    store: storeData.store,
                    onFollowTap: () => storeCtrl().followShop(),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                if (showDigital)
                  SliverToBoxAdapter(
                    child: TabBar.secondary(
                      padding: const EdgeInsets.all(0),
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      controller: tabCtrl,
                      tabs: [
                        Tab(text: tr.products),
                        Tab(text: tr.digital_products),
                      ],
                    ),
                  ),
              ],
              body: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TabBarView(
                  controller: tabCtrl,
                  children: [
                    if (storeData.products.listData.isEmpty)
                      const Center(child: NoItemsAnimation())
                    else
                      MGridViewWithFooter(
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: context.onMobile ? 2 : 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        onNext: () => storeCtrl().next(true),
                        onPrevious: () => storeCtrl().previous(true),
                        pagination: storeData.products.pagination,
                        itemCount: storeData.products.listData.length,
                        builder: (context, index) => ProductCard(
                          product: storeData.products.listData[index],
                          type: CachedKeys.shops,
                        ),
                      ),
                    if (showDigital)
                      if (storeData.digitalProducts.listData.isEmpty)
                        const Center(child: NoItemsAnimation())
                      else
                        MGridViewWithFooter(
                          crossAxisCount: context.onMobile ? 2 : 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          onNext: () => storeCtrl().next(false),
                          onPrevious: () => storeCtrl().previous(false),
                          pagination: storeData.products.pagination,
                          itemCount: storeData.digitalProducts.listData.length,
                          builder: (context, index) => DigitalProductCard(
                            product: storeData.digitalProducts.listData[index],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartButton extends ConsumerWidget {
  const _CartButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartCtrlProvider.select((carts) => carts.valueOrNull?.length ?? 0));
    return IconButton(
      tooltip: context.tr.cart,
      onPressed: () => RouteNames.carts.goNamed(context),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: EbColors.pink,
        textColor: EbColors.ink,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
