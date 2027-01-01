import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/region_settings/controller/region_ctrl.dart';
import 'package:zeina/feature/region_settings/repository/region_repo.dart';
import 'package:zeina/locator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'retry_interceptor.dart';

export 'package:dio/dio.dart' show DioException;

class DioClient {
  DioClient(this._ref) {
    _dio = Dio(_options)..httpClientAdapter = _adapter;
    _dio.interceptors.add(RetryInterceptor(_dio));
    _dio.interceptors.add(_interceptorsWrapper());
    // Debug builds only: in the store build it formatted every request body,
    // passwords included.
    if (kDebugMode) _dio.interceptors.add(talk.dioLogger);
  }

  /// One adapter for the whole app. Each caller makes its own [DioClient], and
  /// a new adapter each time meant a new secure connection for every request.
  static final _adapter = IOHttpClientAdapter(
    createHttpClient: () =>
        HttpClient()..idleTimeout = const Duration(seconds: 30),
  );

  late Dio _dio;

  final _options = BaseOptions(
    baseUrl: Endpoints.baseApiUrl,
    connectTimeout: Endpoints.connectionTimeout,
    receiveTimeout: Endpoints.receiveTimeout,
    responseType: ResponseType.json,
    headers: {'Accept': 'application/json'},
  );

  final Ref _ref;

  Future<Map<String, String?>> header() async {
    final token = locate<SharedPreferences>().getString(PrefKeys.accessToken);
    final langCode = locate<RegionRepo>().getLanguage();
    final currencyUid = locate<RegionRepo>().getCurrency()?.uid;

    return {
      'api-lang': langCode,
      'currency-uid': currencyUid,
      'Authorization': 'Bearer $token',
    };
  }

  // Get:-----------------------------------------------------------------------
  Future<Response> get(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final Response response = await _dio.get(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException {
      rethrow;
    }
  }

  // Post:----------------------------------------------------------------------
  Future<Response> post(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final formData = data == null ? null : FormData.fromMap(data, ListFormat.multiCompatible);

      final Response response = await _dio.post(
        url,
        data: formData,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException {
      rethrow;
    }
  }

  Future<Response> download(
    String url,
    String savePath, {
    void Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final Response response = await _dio.get(
        url,
        onReceiveProgress: onReceiveProgress,
        options: Options(
          headers: {},
          responseType: ResponseType.bytes,
          followRedirects: false,
          validateStatus: (status) {
            return (status ?? 0) < 500;
          },
        ),
      );
      Logger(response.data, 'download');
      return response;
    } on DioException {
      rethrow;
    }
  }

  // Interceptors :----------------------------------------------------------------------
  _interceptorsWrapper() => InterceptorsWrapper(
        onRequest: (options, handler) async {
          final headers = await header();
          options.headers.addAll(headers);
          return handler.next(options);
        },
        onResponse: (res, handler) async {
          final regionRepo = locate<RegionRepo>();
          await regionRepo.setFromResponse(res);
          _ref.invalidate(regionCtrlProvider);

          final statusCtrl = _ref.read(serverStatusProvider.notifier);
          final Map<String, dynamic> response = res.data is Map ? res.data : {};

          final code = response['code'];

          statusCtrl.update(code);
          return handler.next(res);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            _ref.read(authCtrlProvider.notifier).sessionExpired();
          }
          final statusCtrl = _ref.read(serverStatusProvider.notifier);
          final data = error.response?.data;

          if (data is Map?) {
            final response = data ?? {};
            final code = response['code'];
            statusCtrl.update(code);
          }
          return handler.next(error);
        },
      );
}
