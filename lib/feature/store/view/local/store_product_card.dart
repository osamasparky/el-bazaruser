import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';
import 'package:zeina/routes/go_route_name.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../widgets/widgets.dart';

class StoreProductCard extends ConsumerWidget {
  const StoreProductCard({
    super.key,
    required this.store,
    this.direction = Axis.horizontal,
  });

  final StoreModel store;
  final Axis direction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isHorizontal = direction == Axis.horizontal;
    return Container(
      width: isHorizontal ? 210 : double.infinity,
      decoration: BoxDecoration(
        borderRadius: defaultRadius,
        color: context.colors.surface,
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            color: context.colors.primaryContainer.withOpacity(context.isDark ? 0.3 : 0.1),
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Row(
            children: [
              const SizedBox(width: 5),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    width: 0,
                    color: context.colors.secondary,
                  ),
                  color: Colors.white,
                  borderRadius: defaultRadius,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: HostedImage(
                    store.storeLogo,
                    height: 60,
                    width: 60,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: isHorizontal ? 110 : 95,
                    child: Text(
                      store.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge,
                    ),
                  ),
                  Text(
                    '${store.totalProducts} ${context.tr.products}',
                    style: context.textTheme.titleMedium!.copyWith(
                      color: context.colors.secondaryContainer,
                    ),
                  ),
                  KRatingBar(
                    rating: store.rating.toDouble(),
                    itemSize: 15,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  RouteNames.store.pushNamed(
                    context,
                    pathParams: {'id': '${store.storeId}'},
                  );
                },
                child: Text(
                  context.tr.visit_store,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
