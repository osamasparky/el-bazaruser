import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/region_settings/repository/region_repo.dart';
import 'package:zeina/locator.dart';
import 'package:zeina/models/base/api_res_model.dart';
import 'package:zeina/models/base/home_response_data.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final homeRepoProvider = Provider<HomeRepo>((ref) {
  return HomeRepo(ref);
});

class HomeRepo {
  const HomeRepo(this._ref);

  final Ref _ref;

  FutureEither<ApiResponse<HomeResponseData>> getStartUpData() async {
    try {
      final response = await _dio.get(Endpoints.home);

      final homeRes = ApiResponse.fromMap(
        response.data,
        (json) => HomeResponseData.fromMap(json),
      );

      await _save(response.data);

      return right(homeRes);
    } on DioException catch (e, s) {
      final failure = DioExp(e).toFailure(s);
      return left(failure);
    }
  }

  SharedPreferences get _pref => locate<SharedPreferences>();

  String get _place {
    final region = locate<RegionRepo>();
    return '${region.getLanguage()}|${region.getCurrency()?.uid}';
  }

  /// Only the last one is kept, so the phone does not fill up.
  Future<void> _save(dynamic data) async {
    await _pref.setString(CachedKeys.home, jsonEncode({'place': _place, 'answer': data}));
  }

  /// The home page of the last visit, to open at once on a weak connection.
  HomeResponseData? savedHome() {
    try {
      final text = _pref.getString(CachedKeys.home);
      if (text == null) return null;
      final saved = jsonDecode(text) as Map<String, dynamic>;
      if (saved['place'] != _place) return null;
      return ApiResponse.fromMap(saved['answer'], (json) => HomeResponseData.fromMap(json)).data;
    } catch (_) {
      // Saved by another version of the app: load it again.
      _pref.remove(CachedKeys.home);
      return null;
    }
  }

  DioClient get _dio => DioClient(_ref);
}
