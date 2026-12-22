import 'package:collection/collection.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/cart/controller/carts_ctrl.dart';
import 'package:zeina/models/models.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/themes/eb_tokens.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ProductCard extends HookConsumerWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.height = 160,
    this.width = 180,
    this.cId,
    required this.type,
  });

  final ProductsData product;
  final String? type;
  final double height;
  final double width;
  final String? cId;

  /// Discount in whole percent, 0 when there is none.
  int percentValue() {
    num price = product.price;
    num discountPrice = product.discountAmount;
    if (price <= 0) return 0;
    return (((price - discountPrice) / price) * 100).toInt();
  }

  String percent() {
    num price = product.price;
    num discountPrice = product.discountAmount;
    if (price <= 0) return '0 %';
    final total = ((price - discountPrice) / price) * 100;

    final percentage = total.toInt();
    return '$percentage %';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = useState(false);
    final cartList = ref.watch(
          cartCtrlProvider.select((carts) => carts.valueOrNull?.listData),
        ) ??
        [];
    final bool isCart = cartList.any((element) => element.product.uid == product.uid);

    final availableVariant = useState<MapEntry<String, VariantPrice>?>((null));

    useEffect(
      () {
        final variantPrices = product.variantPrices;
        availableVariant.value = variantPrices.entries.firstWhereOrNull((e) => e.value.quantity > 0);
        return null;
      },
      [product.uid],
    );

    final price = availableVariant.value == null ? product.price : availableVariant.value!.value.price;

    final discountPrice =
        availableVariant.value == null ? product.discountAmount : availableVariant.value!.value.discount;
    final isDiscount =
        availableVariant.value == null ? product.isDiscounted : availableVariant.value!.value.isDiscounted;

    final off = percentValue();
    final tt = context.textTheme;
    final colors = context.colors;

    // El-Bazar product card: white, a thin line, radius 22, photo on top with
    // the pink discount pill, then store, name, rating, price and the cyan
    // cart button. Navigation, cart logic and hero tags are unchanged.
    return Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: colors.surface,
        border: Border.all(color: colors.surfaceContainerHighest),
      ),
      child: InkWell(
        onTap: () {
          RouteNames.productDetails.pushNamed(
            context,
            pathParams: {'id': product.uid},
            query: {
              'isRegular': 'true',
              if (type != null) 't': type!,
              if (cId != null) 'cid': cId!,
            },
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                HeroWidget(
                  tag: HeroTags.productImgTag(product, type ?? ''),
                  child: ColoredBox(
                    color: EbColors.ivory,
                    child: HostedImage(
                      height: 130,
                      width: double.infinity,
                      product.featuredImage,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (isDiscount && off > 0)
                  PositionedDirectional(
                    top: 10,
                    start: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: EbColors.pink,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        context.tr.discountPercent(off.toString()),
                        style: tt.labelMedium!.copyWith(color: EbColors.ink, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.store != null)
                    Text(
                      product.store!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall!.copyWith(color: colors.onSurfaceVariant),
                    ),
                  HeroWidget(
                    tag: HeroTags.productNameTag(product, type),
                    child: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 16, color: EbColors.gold),
                      const SizedBox(width: 2),
                      Text(product.rating.avgRating.toStringAsFixed(1), style: tt.labelMedium),
                      const SizedBox(width: 4),
                      Text(
                        '(${product.rating.totalReview})',
                        style: tt.bodySmall!.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const Spacer(),
                      if (!product.availableAny)
                        Text(context.tr.stock_out, style: tt.labelSmall!.copyWith(color: colors.error)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: HeroWidget(
                          tag: HeroTags.productPriceTag(product, type),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  (isDiscount ? discountPrice : price).formate(),
                                  style: tt.titleMedium!.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (isDiscount)
                                Text(
                                  price.formate(),
                                  style: tt.bodySmall!.copyWith(
                                    color: colors.onSurfaceVariant,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      HeroWidget(
                        tag: HeroTags.iconTag(product.uid.ifEmpty(DateTime.now().toString()), type),
                        child: Material(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              isLoading.value = true;
                              await ref.read(cartCtrlProvider.notifier).addToCart(
                                    product: product,
                                    attribute: availableVariant.value?.key,
                                    cUid: cId,
                                  );
                              isLoading.value = false;
                            },
                            child: SizedBox(
                              width: 48,
                              height: 44,
                              child: Center(
                                child: isLoading.value
                                    ? SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: colors.onPrimary),
                                      )
                                    : Icon(
                                        isCart ? Icons.done_rounded : Icons.shopping_cart_outlined,
                                        color: colors.onPrimary,
                                        semanticLabel: context.tr.add_to_cart,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

