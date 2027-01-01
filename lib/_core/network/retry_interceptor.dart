import 'package:dio/dio.dart';

/// Weak connection: a page that failed to load is asked for again, twice, before
/// the person sees an error. Only GET, so nothing is ever ordered or paid twice.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.waits = const [Duration(seconds: 1), Duration(seconds: 3)]});

  final Dio _dio;
  final List<Duration> waits;

  static const _count = 'retry_count';

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final tried = options.extra[_count] as int? ?? 0;
    final lostConnection = switch (err.type) {
      DioExceptionType.connectionError || DioExceptionType.connectionTimeout => true,
      DioExceptionType.unknown => err.response == null && err.error != null,
      _ => false,
    };
    if (!lostConnection || options.method.toUpperCase() != 'GET' || tried >= waits.length) {
      return handler.next(err);
    }

    await Future<void>.delayed(waits[tried]);
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);
    try {
      options.extra[_count] = tried + 1;
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.reject(e); // the second try already went through every interceptor
    }
  }
}
