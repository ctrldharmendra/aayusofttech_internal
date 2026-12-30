import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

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

  // ATTENDENCE OF A MONTH
  static Future attendenceOfOneMonth() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();

    var response = await Apiconnect.dio.get(
      "/attendance/me?from=2026-11-1&to=2026-12-30",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}
