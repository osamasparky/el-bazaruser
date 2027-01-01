import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeina/_core/network/retry_interceptor.dart';

/// Fails with a lost connection [failures] times, then answers.
class _WeakLine implements HttpClientAdapter {
  _WeakLine(this.failures);
  int failures, calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? body, Future<void>? cancel) async {
    calls++;
    if (failures-- > 0) throw const SocketException('lost');
    return ResponseBody.fromString('ok', 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  (Dio, _WeakLine, List<int>) line(int failures) {
    final adapter = _WeakLine(failures);
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;
    final errorsSeen = <int>[];
    dio.interceptors.add(RetryInterceptor(dio, waits: const [Duration.zero, Duration.zero]));
    dio.interceptors.add(InterceptorsWrapper(onError: (e, h) {
      errorsSeen.add(1);
      h.next(e);
    }));
    return (dio, adapter, errorsSeen);
  }

  test('a page is asked for again when the line drops', () async {
    final (dio, adapter, errors) = line(2);
    expect((await dio.get<String>('/home')).data, 'ok');
    expect(adapter.calls, 3);
    expect(errors, isEmpty);
  });

  test('it stops after two more tries and the error is told once', () async {
    final (dio, adapter, errors) = line(9);
    await expectLater(dio.get<String>('/home'), throwsA(isA<DioException>()));
    expect(adapter.calls, 3);
    expect(errors.length, 1);
  });

  test('an order or a payment is never sent twice', () async {
    final (dio, adapter, _) = line(9);
    await expectLater(dio.post<String>('/order'), throwsA(isA<DioException>()));
    expect(adapter.calls, 1);
  });
}
