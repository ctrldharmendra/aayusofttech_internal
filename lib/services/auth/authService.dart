import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/models/auth/authModel.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class Authservice {
  // LOGIN | SERVICE
  static Future login(String email, String password, String tenantCode) async {
    var response = await Apiconnect.dio.post(
      "/auth/login",
      data: {"email": email, "password": password, "tenantCode": tenantCode},
    );
    return response;
  }

  // AUTH ME | SERVICE
  static Future authMe() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();

    var response = await Apiconnect.dio.get(
      "/auth/me",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // CHANGE PASSWORD | SERVICE
  static Future changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    var response = await Apiconnect.dio.post(
      "/auth/change-password",
      data: {"currentPassword": currentPassword, "newPassword": newPassword},
    );
    return response;
  }

  // FORGOT PASSWORD | SERVICE
  static Future forgotPassword(String tenantCode, String email) async {
    var response = await Apiconnect.dio.post(
      "/auth/forgot-password",
      data: {"tenantCode": tenantCode, "email": email},
    );
    return response;
  }

  // EDIT PROFILE, AUTH ME | PUT
  static Future updateProfile(
    String email,
    String userName,
    String fullName,
  ) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.put(
      "/auth/me",
      data: {"email": email, "userName": userName, "fullName": fullName},
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}
