import 'dart:async';

import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/user_dash/controller/dash_ctrl.dart';
import 'package:zeina/feature/user_dash/provider/user_dash_provider.dart';
import 'package:zeina/feature/user_dash/repository/dash_repo.dart';
import 'package:zeina/feature/wishlist/repository/wishlist_repo.dart';
import 'package:zeina/models/base/paged_item.dart';
import 'package:zeina/models/cart/wishlist_model.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final wishlistCtrlProvider = AsyncNotifierProvider<WishlistCtrl, PagedItem<WishlistData>>(WishlistCtrl.new);

class WishlistCtrl extends AsyncNotifier<PagedItem<WishlistData>> {
  @override
  FutureOr<PagedItem<WishlistData>> build() {
    final isLoggedIn = ref.watch(authCtrlProvider);
    if (!isLoggedIn) return const PagedItem.empty();

    final wishlists = ref.watch(userDashProvider.select((value) => value?.wishlists));
    return wishlists ?? const PagedItem.empty();
  }

  WishlistRepo get _repo => ref.watch(wishlistRepoProvider);

  Future<void> paginationHandler(bool isNext) async {
    final stateData = await future;
    final url = isNext ? stateData.pagination?.nextPageUrl : stateData.pagination?.prevPageUrl;

    if (url == null) return;
    state = const AsyncValue.loading();
    final repo = ref.read(userDashRepoProvider);
    final res = await repo.dashFromUrl(url);
    res.fold(
      (l) => state = AsyncError(l, StackTrace.current),
      (r) {
        final orderList = r.data.wishlists;
        return state = AsyncData(orderList);
      },
    );
  }

  Future<void> reload() async {
    if (!ref.watch(authCtrlProvider)) return;
    state = const AsyncValue.loading();
    await ref.read(userDashCtrlProvider.notifier).reload();
    ref.invalidateSelf();
  }

  Future<void> addToWishlist(String? productUid) async {
    if (productUid == null) {
      Toaster.showError(TR.current.something_went_wrong);
      return;
    }
    final res = await _repo.addToWishlist(productUid);

    await res.fold(
      (l) async => Toaster.showError(l),
      (r) async {
        Toaster.showSuccess(r.data.message);
        await ref.read(userDashCtrlProvider.notifier).reload();
      },
    );
  }

  Future<void> deleteWishlist(String uid) async {
    final res = await _repo.deleteWishlist(uid);

    await res.fold(
      (l) async => Toaster.showError(l),
      (r) async {
        await ref.read(userDashCtrlProvider.notifier).reload();
        Toaster.showSuccess(r.data.message);
      },
    );
  }
}
