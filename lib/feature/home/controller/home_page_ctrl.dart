import 'dart:async';

import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/campaign/providers/campaign_provider.dart';
import 'package:zeina/feature/home/repository/home_page_repo.dart';
import 'package:zeina/feature/products/providers/product_providers.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/feature/store/providers/store_providers.dart';
import 'package:zeina/feature/user_dash/controller/dash_ctrl.dart';
import 'package:zeina/models/models.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final homeCtrlProvider = AsyncNotifierProvider<HomeCtrlNotifier, HomeResponseData>(() {
  return HomeCtrlNotifier();
});

class HomeCtrlNotifier extends AsyncNotifier<HomeResponseData> {
  HomeCtrlNotifier();

  HomeRepo get _repo => ref.watch(homeRepoProvider);

  @override
  Future<HomeResponseData> build() async {
    final turn = ++_turn;
    ref.listen(connectionProvider, (before, now) {
      if (before?.valueOrNull == false && now.valueOrNull == true) _refresh(_turn);
    });
    final saved = _repo.savedHome();
    if (saved == null) return _init();

    // Open on the last home page, then put the new one in its place. With no
    // internet the saved one stays.
    Future.microtask(() {
      _egerInits();
      _refresh(turn);
    });
    return saved;
  }

  Future<void> _refresh(int turn) async {
    final res = await _repo.getStartUpData();
    if (turn != _turn) return;
    res.fold((_) {}, (r) {
      state = AsyncData(r.data);
      _setHomeState(r.data);
    });
  }

  /// Rises when the page is built again (new language or currency), so a late
  /// answer for the old one is dropped.
  int _turn = 0;

  Future<HomeResponseData> _init() async {
    state = const AsyncValue.loading();

    final res = await _repo.getStartUpData();

    return res.fold(
      (l) => Future.error(l.message, l.stackTrace),
      (r) {
        _setHomeState(r.data);
        _egerInits();
        return r.data;
      },
    );
  }

  _egerInits() async {
    if (ref.watch(authCtrlProvider)) {
      ref.read(userDashCtrlProvider.notifier);
    }
    ref.read(settingsCtrlProvider.notifier);
  }

  reload([bool reloadAll = true]) async {
    final shown = state.valueOrNull;
    final turn = ++_turn;
    final result = await AsyncValue.guard(() async => await _init());
    if (turn != _turn) return;
    // No internet: say so, and leave what was on the page.
    if (result.hasError && shown != null) {
      Toaster.showError(result.error);
      state = AsyncData(shown);
      return;
    }
    state = result;

    if (reloadAll) {
      if (ref.watch(authCtrlProvider)) {
        await ref.read(userDashCtrlProvider.notifier).reload();
      }
      await ref.read(settingsCtrlProvider.notifier).reload();
    }
  }

  void _setHomeState(HomeResponseData data) async {
    final pref = ref.watch(sharedPrefProvider);

    await pref.setStringList(
      CachedKeys.categories,
      data.categories.categoriesData.map((e) => e.toJson()).toList(),
    );

    await pref.setStringList(
      CachedKeys.brands,
      data.brands.brandsData.map((e) => e.toJson()).toList(),
    );
    if (data.flash != null) {
      await pref.setString(CachedKeys.flash, data.flash!.toJson());
    }

    await pref.setString(
      CachedKeys.newProducts,
      data.newArrival.toJson((data) => data.toJson()),
    );

    await pref.setString(
      CachedKeys.todaysProducts,
      data.todayDeals.toJson((data) => data.toJson()),
    );

    await pref.setString(
      CachedKeys.bestSaleProducts,
      data.bestSelling.toJson((data) => data.toJson()),
    );

    await pref.setString(
      CachedKeys.digitalProducts,
      data.digitalProducts.toJson((data) => data.toJson()),
    );

    await pref.setString(
      CachedKeys.suggestedProducts,
      data.suggestedProducts.toJson((data) => data.toJson()),
    );
    ref.invalidate(productListProvider);

    await pref.setString(
      CachedKeys.shops,
      data.stores.toJson((data) => data.toJson()),
    );
    ref.invalidate(storeListProvider);

    await pref.setString(
      CachedKeys.campaigns,
      data.campaigns.toJson((data) => data.toJson()),
    );
    ref.invalidate(campaignListProvider);
  }
}
