// import 'package:requests_inspector/requests_inspector.dart';
// import 'package:dio/dio.dart';

// class Apiconnect {
//   static const String apiVersion = "1";
//   static var dio = Dio(
//     BaseOptions(baseUrl: "https://softtechtask.gyanbato.com/Api/v${apiVersion}"),
//   )..interceptors.add(RequestsInspectorInterceptor());
// }




import 'package:dio/dio.dart';
import 'package:requests_inspector/requests_inspector.dart';

import 'package:aayuemployeetracking/controllers/auth/authInterceptorController.dart';
import 'dart:async';

class Apiconnect {
  static const String apiVersion = "1";

  /// Base host including the `/Api` virtual path, without the `/v1` suffix.
  /// Used to build the SignalR hub URL (e.g. .../Api/hubs/chat).
  static String get rootUrl =>
      dio.options.baseUrl.replaceFirst(RegExp(r'/v\d+$'), '');

  static String get chatHubUrl => '$rootUrl/hubs/chat';

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: "https://softtechtask.gyanbato.com/Api/v$apiVersion",
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(RequestsInspectorInterceptor());

    dio.interceptors.add(
      _RetryInterceptor(),
    );

    dio.interceptors.add(
      Authinterceptorcontroller(dio),
    );

    return dio;
  }
}

class _RetryInterceptor extends Interceptor {
  static const int _maxRetries = 3;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final retries = (options.extra['retries'] as int?) ?? 0;
    final isConnectionError =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.unknown;
    final isHostLookup =
        (err.message ?? '').toLowerCase().contains('host lookup') ||
        (err.error?.toString().toLowerCase().contains('host lookup') ?? false);
    if (retries < _maxRetries && (isConnectionError || isHostLookup)) {
      options.extra['retries'] = retries + 1;
      await Future.delayed(Duration(milliseconds: 500 * (retries + 1)));
      try {
        final response = await Apiconnect.dio.fetch(options);
        return handler.resolve(response);
      } catch (e) {
        if (e is DioException) {
          return handler.next(e);
        }
      }
    }
    return handler.next(err);
  }
}
