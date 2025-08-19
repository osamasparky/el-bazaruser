import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final settingsRepoProvider = Provider<SettingsRepo>((ref) => SettingsRepo(ref));

class SettingsRepo {
  SettingsRepo(this._ref);

  final Ref _ref;

  FutureEither<ApiResponse<ConfigModel>> getConfig() async {
    try {
      final response = await _dio.get(Endpoints.config);

      final configRes = ApiResponse.fromMap(
        response.data,
        (json) => ConfigModel.fromMap(json),
      );

      return right(configRes);
    } on DioException catch (e, s) {
      final failure = DioExp(e).toFailure(s);
      return left(failure);
    }
  }

  DioClient get _dio => DioClient(_ref);
}
