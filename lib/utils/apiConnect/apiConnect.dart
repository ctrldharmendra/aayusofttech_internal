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

class Apiconnect {
  static const String apiVersion = "1";

  static final Dio dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl:
            "https://softtechtask.gyanbato.com/Api/v$apiVersion",
      ),
    );

    dio.interceptors.add(RequestsInspectorInterceptor());

    dio.interceptors.add(
      Authinterceptorcontroller(dio),
    );

    return dio;
  }
}
