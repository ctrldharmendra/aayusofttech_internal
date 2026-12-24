
import 'package:aayuemployeetracking/controllers/auth/AuthSessionController.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class Authinterceptorcontroller extends Interceptor {
  final Dio dio;
  final storage = GetStorage();

  Future<String>? _refreshFuture;

  Authinterceptorcontroller(this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    String? token = storage.read('accessToken');

    if (token?.isNotEmpty ?? false) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only handle 401 responses
    if (err.response?.statusCode != 401 ||
        err.requestOptions.extra['retried'] == true ||
        err.requestOptions.path.contains('/auth/refresh')) {
      return handler.next(err);
    }

    try {
      // Refresh only once for multiple simultaneous 401 requests
      _refreshFuture ??= _refreshToken();

      final newToken = await _refreshFuture!;

      _refreshFuture = null;

      // Retry original request
      final options = err.requestOptions;

      options.headers['Authorization'] = 'Bearer $newToken';
      options.extra['retried'] = true;

      final response = await dio.fetch(options);

      return handler.resolve(response);

    } catch (e) {
  _refreshFuture = null;

  if (e is DioException && e.response?.statusCode == 401) {
    Get.find<AuthSessionController>()
        .showSessionExpiredDialog();
  }

  return handler.next(err);
}
  }

  Future<String> _refreshToken() async {
    final refreshToken = storage.read('refreshToken');

    if (refreshToken == null) {
      throw Exception('Refresh token not found');
    }

    // Call refresh API using existing Dio
    final response = await dio.post(
      '/auth/refresh',
      data: {
        'refreshToken': refreshToken,
      },
      options: Options(
        extra: {
          'retried': true,
        },
      ),
    );

    final data = response.data['data'];

    final newAccessToken = data['accessToken'];
    final newRefreshToken = data['refreshToken'];

    // Save new tokens
    await storage.write('accessToken', newAccessToken);
    await storage.write('refreshToken', newRefreshToken);

    return newAccessToken;
  }
}
