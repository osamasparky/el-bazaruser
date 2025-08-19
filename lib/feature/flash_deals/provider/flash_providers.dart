import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final flashDealProvider = Provider.autoDispose<FlashDeal?>((ref) {
  final pref = ref.watch(sharedPrefProvider);
  final flash = pref.getString(CachedKeys.flash);
  if (flash == null) return null;
  return FlashDeal.fromJson(flash);
});
