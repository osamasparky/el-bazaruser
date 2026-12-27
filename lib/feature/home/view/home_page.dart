import 'package:zeina/models/settings/config_model.dart' show kDefaultHomeLayout;
import 'package:zeina/_core/common/popup_ads.dart';
import 'package:badges/badges.dart' as badges;
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/brands/view/brands_showcase.dart';
import 'package:zeina/feature/cart/controller/carts_ctrl.dart';
import 'package:zeina/feature/categories/view/category_showcase.dart';
import 'package:zeina/feature/flash_deals/view/flash_view.dart';
import 'package:zeina/feature/home/controller/home_page_ctrl.dart';
import 'package:zeina/feature/home/view/local/campaign_slider.dart';
import 'package:zeina/feature/home/view/local/counter_view.dart';
import 'package:zeina/feature/home/view/local/home_loading.dart';
import 'package:zeina/feature/home/view/local/product_showcase.dart';
import 'package:zeina/feature/home/view/local/section_header.dart';
import 'package:zeina/feature/home/view/local/slider.dart';
import 'package:zeina/feature/home/view/local/suggest_product.dart';
import 'package:zeina/feature/products/view/all_product_showcase.dart';
import 'package:zeina/feature/products/view/local/digital_product_showcase.dart';
import 'package:zeina/feature/search/view/search_dialog.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/store/view/local/store_showcase.dart';
import 'package:zeina/feature/user_dash/provider/user_dash_provider.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/themes/eb_tokens.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'home_init_page.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartList = ref.watch(cartCtrlProvider);
    final frontendSection = ref.watch(settingsProvider.select((v) => v?.frontendSection));
    final homeLayout = ref.watch(settingsProvider.select((v) => v?.homeLayout)) ?? kDefaultHomeLayout;

    final isLoggedIn = ref.watch(authCtrlProvider);
    final homePageData = ref.watch(homeCtrlProvider);
    final promotionBanners = ref.watch(settingsProvider.select((value) => value?.promotionalBanners));

    final [pb1, pb2, ..._] = promotionBanners ?? [null, null];

    final user = ref.watch(userDashProvider.select((value) => value?.user));

    final homeReload = useCallback(() async {
      await ref.read(homeCtrlProvider.notifier).reload();
    });
    final tr = context.tr;
    return PopupAdGate(
      place: 'home',
      child: HomeInitPage(
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, r) {
            if (didPop) return;

            showExitDialog(context);
          },
          child: Scaffold(
            appBar: KAppBar(
              leadingWidth: 64,
              leading: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Center(
                  child: isLoggedIn
                      ? InkWell(
                          borderRadius: BorderRadius.circular(100),
                          onTap: user == null ? null : () => RouteNames.userProfile.pushNamed(context),
                          child: HeroWidget(
                            tag: user?.image ?? 'user',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: HostedImage.square(
                                user?.image ?? 'user',
                                dimension: 44,
                                errorIcon: Icons.person,
                              ),
                            ),
                          ),
                        )
                      : IconButton(
                          onPressed: () => RouteNames.login.goNamed(context),
                          icon: const Icon(Icons.person_outline_rounded),
                          tooltip: tr.login,
                        ),
                ),
              ),
              title: Image.asset(
                context.isDark ? Assets.logo.logoDark.path : Assets.logo.logoWhite.path,
                height: 40,
                semanticLabel: 'El-Bazar',
              ),
              actions: [
                IconButton(
                  tooltip: tr.cart,
                  onPressed: () => RouteNames.carts.goNamed(context),
                  icon: badges.Badge(
                    showBadge: cartList.value?.isNotEmpty ?? false,
                    badgeStyle: const badges.BadgeStyle(badgeColor: EbColors.pink),
                    badgeContent: Text(
                      '${cartList.value?.listData.length ?? ''}',
                      style: context.textTheme.labelSmall?.copyWith(color: EbColors.ink, fontWeight: FontWeight.w700),
                    ),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: SafeArea(
              bottom: false,
              child: Center(
                child: RefreshIndicator(
                  onRefresh: homeReload,
                  child: SingleChildScrollView(
                    physics: defaultScrollPhysics,
                    child: homePageData.when(
                      error: (err, s) => ErrorView.reload(err, s, () => homeReload()),
                      loading: () => const HomePageLoading(),
                      data: (homeData) {
                        final blocks = <String, List<Widget>>{
                          'slider': [
                            //! image slider :-------------------------------
                            if (homeData.isSliderNotEmpty) ImageSlider(banners: homeData.banners.bannersData),
                            const SizedBox(height: 5),
                          ],
                          'categories': [
                            //! Categories :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: tr.category,
                                    onTrailingTap: () {
                                      RouteNames.categories.goNamed(context);
                                    },
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.isCategoriesNotEmpty)
                                    CategoryShowcase(
                                      categories:
                                          homeData.categories.categoriesData.takeFirst(context.onMobile ? 8 : 16),
                                    )
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 25),
                          ],
                          'flash_sale': [
                            //! Flash Sale :----------------------------------
                            if (homeData.flash != null) ...[
                              Container(
                                decoration: BoxDecoration(
                                  color: EbColors.ivory,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                margin: const EdgeInsets.symmetric(horizontal: 12),
                                padding: defaultPadding.copyWith(bottom: 20, top: 5),
                                child: Column(
                                  children: [
                                    FlashTimeCounter(
                                      onlyTimer: false,
                                      duration: homeData.flash!.endDate.difference(DateTime.now()),
                                      section: frontendSection?.flashSale,
                                    ),
                                    InkWell(
                                      onTap: () {
                                        RouteNames.flashDeals.pushNamed(context);
                                      },
                                      child: FlashDealView(
                                        products: homeData.flash!.products,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 15),
                            ],
                          ],
                          'campaigns': [
                            //! Campaign :-----------------------------------------
                            if (homeData.isCampaignsNotEmpty) ...[
                              Padding(
                                padding: defaultPadding,
                                child: SectionHeader(
                                  title: frontendSection?.campaign?.heading ?? '',
                                  onTrailingTap: () {
                                    RouteNames.campaigns.goNamed(context);
                                  },
                                ),
                              ),
                              const SizedBox(height: 5),
                              CampaignSlider(
                                campaigns: homeData.campaigns.listData,
                              ),
                              const SizedBox(height: 15),
                            ],
                          ],
                          'suggested': [
                            //! Suggest Product :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: tr.suggest_product,
                                    onTrailingTap: () {
                                      RouteNames.productsView.goNamed(
                                        context,
                                        query: {'t': CachedKeys.suggestedProducts},
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.isSuggestedProductsNotEmpty)
                                    SuggestProductView(
                                      products: homeData.suggestedProducts.listData,
                                    )
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ],
                          'todays_deal': [
                            //! TOdays deals :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: frontendSection?.todaysDeal?.heading ?? '',
                                    onTrailingTap: () {
                                      RouteNames.productsView.goNamed(
                                        context,
                                        query: {'t': CachedKeys.todaysProducts},
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.isTodaysDealNotEmpty)
                                    ProductShowcase(
                                      products: homeData.todayDeals.listData.takeFirst(),
                                      type: CachedKeys.todaysProducts,
                                    )
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                  const SizedBox(height: 15),
                                ],
                              ),
                            ),
                          ],
                          'best_selling': [
                            //! Best selling Products :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: frontendSection?.bestSelling?.heading ?? '',
                                    onTrailingTap: () {
                                      RouteNames.productsView.goNamed(
                                        context,
                                        query: {'t': CachedKeys.bestSaleProducts},
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.isBestSellingNotEmpty)
                                    ProductShowcase(
                                      products: homeData.bestSelling.listData,
                                      type: CachedKeys.bestSaleProducts,
                                    )
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                  const SizedBox(height: 25),
                                ],
                              ),
                            ),
                          ],
                          'banner_1': [
                            //! promotional banner 1nst :----------------------------------
                            if (pb1 != null)
                              InkWell(
                                child: HostedImage(
                                  pb1,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            const SizedBox(height: 15),
                          ],
                          'new_arrivals': [
                            //! New Arrival :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: frontendSection?.newArrivals?.heading ?? '',
                                    onTrailingTap: () {
                                      RouteNames.productsView.goNamed(
                                        context,
                                        query: {'t': CachedKeys.newProducts},
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.newArrival.listData.isNotEmpty)
                                    ProductShowcase(
                                      products: homeData.newArrival.listData,
                                      type: CachedKeys.newProducts,
                                    )
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                  const SizedBox(height: 15),
                                ],
                              ),
                            ),
                          ],
                          'brands': [
                            //! Brands :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: tr.brands,
                                    onTrailingTap: () => RouteNames.brands.goNamed(context),
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.brands.brandsData.isNotEmpty)
                                    BrandShowcase(
                                      brands: homeData.brands.brandsData.takeFirst(context.onMobile ? 6 : 10),
                                    )
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                  const SizedBox(height: 15),
                                ],
                              ),
                            ),
                          ],
                          'digital': [
                            //! Digital Products :----------------------------
                            // Hidden when the section is off in the admin (Frontend sections)
                            // or there are no active digital products; shows again when re-enabled.
                            if (frontendSection?.digitalProducts != null &&
                                homeData.digitalProducts.listData.isNotEmpty)
                              Padding(
                                padding: defaultPadding,
                                child: Column(
                                  children: [
                                    SectionHeader(
                                      title: frontendSection?.digitalProducts?.heading ?? '',
                                      onTrailingTap: () {
                                        RouteNames.productsView.goNamed(
                                          context,
                                          query: {'t': CachedKeys.digitalProducts},
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 5),
                                    if (homeData.digitalProducts.listData.isNotEmpty)
                                      DigitalProductShowcase(
                                        data: homeData.digitalProducts.listData,
                                      )
                                    else
                                      Center(
                                        child: NoItemsAnimation(
                                          hight: 100,
                                          style: context.textTheme.bodyLarge,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                          'stores': [
                            //! Store :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: Column(
                                children: [
                                  SectionHeader(
                                    title: tr.store,
                                    onTrailingTap: () {
                                      RouteNames.allStore.pushNamed(context);
                                    },
                                  ),
                                  const SizedBox(height: 5),
                                  if (homeData.isStoresNotEmpty)
                                    StoreShowcase(homeData.stores.listData)
                                  else
                                    Center(
                                      child: NoItemsAnimation(
                                        hight: 100,
                                        style: context.textTheme.bodyLarge,
                                      ),
                                    ),
                                  const SizedBox(height: 25),
                                ],
                              ),
                            ),
                          ],
                          'banner_2': [
                            //! promotional banner 2nd :----------------------------------
                            if (pb2 != null)
                              InkWell(
                                child: HostedImage(
                                  pb2,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            const SizedBox(height: 15),
                          ],
                          'category_sections': [
                            //! Dynamic Category :----------------------------------
                            for (final category in homeData.dynamicCategory)
                              if (category.products.isNotEmpty)
                                Padding(
                                  padding: defaultPadding,
                                  child: Column(
                                    children: [
                                      SectionHeader(
                                        title: category.homeTitle ?? '',
                                        onTrailingTap: () {
                                          RouteNames.categoryProducts.pushNamed(
                                            context,
                                            pathParams: {'id': category.category.uid},
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 5),
                                      ProductShowcase(
                                        products: category.products.listData,
                                        type: category.homeTitle ?? HeroTags.random,
                                      ),
                                      const SizedBox(height: 15),
                                    ],
                                  ),
                                ),
                          ],
                        };
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //! greeting + search pill :---------------------
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isLoggedIn ? '${tr.hello} ${user?.name ?? ''}' : tr.hello_guest,
                                    style:
                                        context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                                  ),
                                  const SizedBox(height: 8),
                                  Material(
                                    color: context.colors.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(999),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(999),
                                      onTap: () => showDialog(
                                        context: context,
                                        builder: (context) => const SearchDialog(),
                                      ),
                                      child: SizedBox(
                                        height: 50,
                                        child: Row(
                                          children: [
                                            const SizedBox(width: 16),
                                            Icon(Icons.search_rounded, color: context.colors.onSurfaceVariant),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                tr.searchProductOrStore,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: context.textTheme.bodyLarge
                                                    ?.copyWith(color: context.colors.onSurfaceVariant),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Blocks in the order set in Admin > App home screen.
                            for (final key in homeLayout) ...?blocks[key],

                            //! All products :----------------------------------
                            Padding(
                              padding: defaultPadding,
                              child: SectionHeader(
                                title: tr.all_product,
                                onTrailingTap: () {
                                  RouteNames.productsView.pushNamed(
                                    context,
                                    query: {'t': CachedKeys.allProducts},
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 5),

                            const Padding(
                              padding: defaultPadding,
                              child: AllProductShowcase(),
                            ),
                            const SizedBox(height: 30),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
