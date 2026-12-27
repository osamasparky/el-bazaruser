import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/home/view/home_init_page.dart';
import 'package:zeina/feature/on_board/controller/onboard_ctrl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'go_route_name.dart';
import 'page/error_route_page.dart';
import 'route_list.dart';

final goRoutesProvider = Provider.autoDispose<GoRouter>((ref) {
  final rootNavigator = GlobalKey<NavigatorState>(debugLabel: 'root');
  Toaster.navigator = rootNavigator;

  final routeList = ref.watch(routeListProvider(rootNavigator));

  final isFirst = ref.watch(onboardCtrlProvider);

  final serverStatus = ref.watch(serverStatusProvider);

  final router = GoRouter(
    navigatorKey: rootNavigator,
    initialLocation: RouteNames.home.path,
    routes: routeList,
    redirect: (context, state) {
      final current = state.uri.toString();
      HomeInitPage.route = current;
      Logger(current, 'ROUTE');

      final statusResult = serverStatus.paths;

      if (statusResult != null) return statusResult;

      // Back online (or out of maintenance): leave the status page.
      const statusPages = [RouteNames.noInternet, RouteNames.maintenance, RouteNames.invalidPurchase];
      if (statusPages.any((r) => state.uri.path == r.path)) return RouteNames.home.path;

      if (isFirst) return RouteNames.onboard.path;

      return null;
    },
    observers: [RouteOBS()],
    errorBuilder: (context, state) => ErrorRoutePage(error: state.error),
  );

  return router;
});

class RouteOBS extends NavigatorObserver {
  @override
  void didPop(Route route, Route? previousRoute) {
    HomeInitPage.route = '';
  }
}
