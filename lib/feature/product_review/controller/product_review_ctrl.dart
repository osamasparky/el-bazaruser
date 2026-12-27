// ignore_for_file: use_build_context_synchronously

import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/product_review/repository/product_review_repo.dart';
import 'package:zeina/feature/products/controller/product_ctrl.dart';
import 'package:zeina/models/models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final reviewCtrlProvider = StateNotifierProvider.family<ReviewNotifier, ReviewPostData, String>((ref, uid) {
  final data = ReviewPostData(uid: uid, review: '', rate: 0);
  return ReviewNotifier(ref, data);
});

class ReviewNotifier extends StateNotifier<ReviewPostData> {
  ReviewNotifier(this._ref, ReviewPostData data) : super(data);

  final reviewCtrl = TextEditingController();

  final Ref _ref;

  updateRating(double rating) {
    state = state.copyWith(rate: rating.toInt());
  }

  submitReview(BuildContext context) async {
    Toaster.showLoading(TR.current.loading_msg);
    state = state.copyWith(review: reviewCtrl.text);

    final res = await _repo.submitReview(state.toMap());
    context.pop;

    res.fold(
      (l) => Toaster.showError(l),
      (r) {
        _ref.read(productCtrlProvider((uid: state.uid, campaignId: null, isRegular: true)).notifier).silentReload();
        Toaster.showSuccess(r.data.message);
      },
    );
  }

  ReviewRepo get _repo => _ref.watch(reviewRepoProvider);
}
