import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/user_profile/controller/user_profile_ctrl.dart';
import 'package:zeina/feature/user_profile/view/local/order_slider.dart';
import 'package:zeina/feature/user_profile/view/local/user_appbar.dart';
import 'package:zeina/feature/user_profile/view/local/user_order_card.dart';
import 'package:zeina/models/models.dart';
import 'package:zeina/models/order/order_status.dart';
import 'package:zeina/routes/go_route_name.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../user_dash/provider/user_dash_provider.dart';

class UserProfileView extends HookConsumerWidget {
  const UserProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final userDash = ref.watch(userDashProvider);
    if (userDash == null) return ErrorView.withScaffold(TR.current.something_went_wrong);
    final authCtrl = useCallback(() => ref.read(authCtrlProvider.notifier));
    final orderCount = userDash.orders.listData.length + userDash.digitalOrders.listData.length;
    final digitalOrder = userDash.digitalOrders.listData.length;
    final showDigital =
        digitalOrder > 0 || (ref.watch(settingsProvider.select((s) => s?.settings.digitalProducts)) ?? false);
    final shippedOrder = userDash.orders.listData.where((e) => e.status == OrderStatus.shipped);
    final toReview = userDash.orders.listData.where((e) => e.status == OrderStatus.delivered);

    final isLogout = useState(false);
    final tr = context.tr;
    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(onPressed: () => context.pop()),
        actions: [
          MenuAnchor(
            menuChildren: [
              MenuItemButton(
                onPressed: () => RouteNames.userEditing.pushNamed(context),
                leadingIcon: const Icon(Icons.edit_rounded, size: 20),
                child: Text(tr.edit_profile),
              ),
              MenuItemButton(
                onPressed: () => RouteNames.changePassword.pushNamed(context),
                leadingIcon: const Icon(Icons.password, size: 20),
                child: Text(tr.update_password),
              ),
              MenuItemButton(
                onPressed: () => _confirmDeleteAccount(context, ref),
                leadingIcon: Icon(Icons.delete_forever_rounded, size: 20, color: context.colors.error),
                child: Text(tr.delete_account, style: TextStyle(color: context.colors.error)),
              ),
            ],
            builder: (_, controller, __) => IconButton(
              onPressed: controller.open,
              icon: const Icon(Icons.more_vert),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size(double.infinity, 100),
          child: UserAppbar(user: user),
        ),
      ),
      body: Padding(
        padding: defaultPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: UserOrderCard(
                    icon: Icons.shopping_cart,
                    onTap: () {
                      RouteNames.orders.pushNamed(context);
                    },
                    title: tr.all_order,
                    subtitle: '${tr.total} : ${orderCount.toString()}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: UserOrderCard(
                    icon: Icons.trolley,
                    onTap: () {
                      RouteNames.orders.pushNamed(
                        context,
                        query: {'status': OrderStatus.shipped.name},
                      );
                    },
                    title: tr.shipped_order,
                    subtitle: '${tr.total} : ${shippedOrder.length.toString()}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (showDigital) ...[
                  Expanded(
                    child: UserOrderCard(
                      icon: Icons.account_balance_wallet_outlined,
                      onTap: () {
                        RouteNames.orders.pushNamed(context, query: {'tab': '1'});
                      },
                      title: tr.digital_order,
                      subtitle: '${tr.total} : $digitalOrder',
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: UserOrderCard(
                    icon: Icons.rate_review_rounded,
                    onTap: () {
                      RouteNames.orders.pushNamed(
                        context,
                        query: {'status': OrderStatus.delivered.name},
                      );
                    },
                    title: tr.to_review,
                    subtitle: '${tr.total} : ${toReview.length.toString()}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (userDash.orders.listData.isNotEmpty) OrderSliderView(userDash: userDash),
            const Spacer(),
            SubmitButton(
              onPressed: () async {
                isLogout.value = true;
                await authCtrl().logOut();
                isLogout.value = false;
              },
              width: context.width,
              isLoading: isLogout.value,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout),
                  const SizedBox(width: 20),
                  Text(tr.logout),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final tr = context.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr.delete_account_title),
        content: Text(tr.delete_account_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: ctx.colors.error),
            child: Text(tr.delete_account_confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final deleted = await ref.read(authCtrlProvider.notifier).deleteAccount();
    if (deleted && context.mounted) RouteNames.home.goNamed(context);
  }
}
