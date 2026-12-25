import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/cart/controller/carts_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/user_dash/provider/user_dash_provider.dart';
import 'package:zeina/routes/go_route_name.dart';
import 'package:zeina/main.export.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:url_launcher/url_launcher.dart';

class ProductFabButton extends HookConsumerWidget {
  const ProductFabButton({
    super.key,
    required this.product,
    required this.selectedVariant,
    required this.campaignId,
    required this.onReviewTap,
    required this.isInStock,
    required this.onBuyTap,
  });

  final Function()? onReviewTap;
  final Function()? onBuyTap;
  final String? campaignId;
  final bool isInStock;
  final Either<ProductsData, DigitalProduct> product;

  final String? selectedVariant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderedProducts = ref.watch(userDashProvider)?.allOrderedProductsID;
    final whatsApp = ref.watch(settingsProvider.select((v) => v?.settings.whatsappConfig));

    final isLoggedIn = ref.watch(authCtrlProvider);

    final cartsCtrl = useCallback(() => ref.read(cartCtrlProvider.notifier));

    final uid = product.fold((l) => l.uid, (r) => r.uid);
    final canReview = orderedProducts?.contains(uid) ?? false;

    final enableCart = isInStock;
    final isLoading = useState(false);

    final seller = product.fold((l) => l.store, (r) => r.store);

    final (waNum, isActive) = (seller?.whatsappNumber, seller?.whatsappActive ?? false);

    final useSeller = (waNum?.isNotEmpty ?? false) && isActive;
    final adminWAActive = whatsApp?.enabled ?? false;

    void orderViaWhatsapp() async {
      if (whatsApp == null) return;

      // WhatsApp ordering is for signed-in customers only.
      if (!isLoggedIn) {
        Toaster.showInfo(context.tr.login_to_order_whatsapp);
        RouteNames.login.pushNamed(context);
        return;
      }

      final query = {
        'phone': useSeller ? waNum : whatsApp.phone,
        'text': whatsApp.messageBuilder(product, selectedVariant ?? ''),
        'type': 'phone_number',
        'app_absent': '0',
      };

      final uri = Uri(
        scheme: 'https',
        host: 'api.whatsapp.com',
        path: 'send/',
        queryParameters: query,
      );

      await launchUrl(uri);
    }

    final showForAdmin = adminWAActive && seller == null;

    final showReview = isLoggedIn && canReview && onReviewTap != null;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      color: context.colors.surface,
      child: SeparatedRow(
        separatorBuilder: () => const Gap(5),
        children: [
          if (showReview)
            CircularButton.filled(
              fillColor: context.colors.secondaryContainer,
              margin: defaultPaddingAll.copyWith(right: 0),
              onPressed: onReviewTap,
              iconSize: 22,
              icon: const Icon(Icons.star_border_rounded),
            ),
          Expanded(
            flex: 3,
            child: SubmitButton(
              height: 50,
              isLoading: isLoading.value,
              onPressed: enableCart
                  ? () async {
                      isLoading.value = true;
                      product.fold(
                        (l) async => await cartsCtrl().addToCart(
                          product: l,
                          attribute: selectedVariant,
                          cUid: campaignId,
                        ),
                        (r) => onBuyTap?.call(),
                      );

                      isLoading.value = false;
                    }
                  : null,
              icon: showReview ? null : const Icon(Icons.shopping_basket_rounded),
              child: Text(
                product.fold(
                  (l) => context.tr.add_to_cart,
                  (r) => context.tr.choose_attributes,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (adminWAActive)
            if (showForAdmin || useSeller)
              Expanded(
                flex: 3,
                child: SubmitButton(
                  height: 50,
                  isLoading: isLoading.value,
                  style: FilledButton.styleFrom(
                    // WhatsApp green with charcoal text (readable, El-Bazar rule).
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: const Color(0xFF2B2B2B),
                  ),
                  onPressed: enableCart ? () => orderViaWhatsapp() : null,
                  icon: const Icon(Icons.chat),
                  child: Text(
                    context.tr.waOrder,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
