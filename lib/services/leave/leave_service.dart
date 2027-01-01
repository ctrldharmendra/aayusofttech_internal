import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class LeaveService {
  // GET LEAVE STATUSES
  static Future leaveStatuses() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.get(
      "/leave/statuses",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // GET MY LEAVE REQUESTS
  static Future leaveRequests({String? status}) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    final queryParams = <String, dynamic>{};
    if (status != null && status.isNotEmpty && status != 'All') {
      queryParams['status'] = status;
    }
    var response = await Apiconnect.dio.get(
      "/leave/requests/me",
      queryParameters: queryParams.isEmpty ? null : queryParams,
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // GET LEAVE TYPES
  static Future leaveTypes() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.get(
      "/leave/types",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // APPLY LEAVE
  static Future applyLeave(Map<String, dynamic> data) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.post(
      "/leave/requests",
      data: data,
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // CANCEL LEAVE
  static Future cancelLeave(String id) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.post(
      "/leave/requests/$id/cancel",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}