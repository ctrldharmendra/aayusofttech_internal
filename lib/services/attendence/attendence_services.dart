import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

enum AttendanceRange { week, month }

class AttendenceServices {
  // SUMMARY OF USER | SERVICE
  static Future userSummary() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();

    var response = await Apiconnect.dio.get(
      "/me/summary",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // ATTENDENCE OF A RANGE (THIS WEEK / THIS MONTH)
  static Future attendenceOfRange({
    required String from,
    required String to,
  }) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();

    final response = await Apiconnect.dio.get(
      '/attendance/me',
      queryParameters: {'from': from, 'to': to},
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}
