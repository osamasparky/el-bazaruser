import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/orders/view/local/order_tile.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/user_dash/controller/dash_ctrl.dart';
import 'package:zeina/models/models.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class OrderListView extends HookConsumerWidget {
  const OrderListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusQuery = context.query('status');
    final tab = context.query('tab');

    final userDash = ref.watch(userDashCtrlProvider);
    final userDashCtrl = useCallback(() => ref.read(userDashCtrlProvider.notifier));
    final tr = context.tr;
    // People who already bought digital items keep seeing those orders.
    final showDigital = (ref.watch(settingsProvider.select((s) => s?.settings.digitalProducts)) ?? false) ||
        (userDash.valueOrNull?.digitalOrders.listData.isNotEmpty ?? false);
    return DefaultTabController(
      initialIndex: tab == null || !showDigital ? 0 : tab.asInt,
      length: showDigital ? 2 : 1,
      child: Scaffold(
        appBar: KAppBar(
          toolbarHeight: kToolbarHeight,
          leading: SquareButton.backButton(
            onPressed: () => context.pop(),
          ),
          title: statusQuery == null
              ? Text(tr.my_order)
              : Text('${tr.my_order} - ${OrderStatus.values.byName(statusQuery).title}'),
          bottom: !showDigital
              ? null
              : TabBar(
                  tabs: [
                    Tab(child: Text(tr.orders)),
                    Tab(child: Text(tr.digital_order)),
                  ],
                ),
        ),
        body: userDash.when(
          loading: () => Loader.list(),
          error: (error, s) => ErrorView.reload(error, s, () => userDashCtrl().reload()),
          data: (dash) {
            var UserDashModel(:orders, :digitalOrders) = dash;

            final status = statusQuery == null ? null : OrderStatus.values.byName(statusQuery);

            if (status != null) {
              orders = orders.copyWith(
                listData: orders.listData.where((element) => element.status == status).toList(),
              );
              digitalOrders = digitalOrders.copyWith(
                listData: digitalOrders.listData.where((element) => element.status == status).toList(),
              );
            }
            return TabBarView(
              children: [
                RefreshIndicator(
                  onRefresh: () => userDashCtrl().reload(),
                  child: ListViewWithFooter(
                    physics: defaultScrollPhysics,
                    onNext: () => userDashCtrl().orderPaginationHandler(true, false),
                    onPrevious: () => userDashCtrl().orderPaginationHandler(false, false),
                    pagination: orders.pagination,
                    itemCount: orders.listData.length,
                    emptyListWidget: const Center(child: NoItemsAnimationWithFooter()),
                    itemBuilder: (context, index) {
                      orders.listData.sort(
                        (a, b) => b.orderDate.compareTo(a.orderDate),
                      );
                      final order = orders.listData[index];
                      return OrderTile(order: order);
                    },
                  ),
                ),
                if (showDigital)
                  RefreshIndicator(
                    onRefresh: () => userDashCtrl().reload(),
                    child: ListViewWithFooter(
                      physics: defaultScrollPhysics,
                      onNext: () => userDashCtrl().orderPaginationHandler(true, true),
                      onPrevious: () => userDashCtrl().orderPaginationHandler(false, true),
                      pagination: digitalOrders.pagination,
                      itemCount: digitalOrders.listData.length,
                      emptyListWidget: const Center(child: NoItemsAnimationWithFooter()),
                      itemBuilder: (context, index) {
                        digitalOrders.listData.sort(
                          (a, b) => b.orderDate.compareTo(a.orderDate),
                        );
                        final order = digitalOrders.listData[index];
                        return OrderTile(order: order);
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
