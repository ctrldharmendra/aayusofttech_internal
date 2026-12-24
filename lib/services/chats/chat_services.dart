import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

class ChatServices {
  static Options _authOptions() {
    final accessToken = Get.find<Storagecontroller>().getAccessToken();
    return Options(headers: {'Authorization': 'Bearer $accessToken'});
  }

  static Future<Response> getUsers() async {
    return Apiconnect.dio.get('/chat/users', options: _authOptions());
  }

  static Future<Response> getConversations() async {
    return Apiconnect.dio.get('/chat/conversations', options: _authOptions());
  }
}