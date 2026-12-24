import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class TasksService {




  // GET ASSIGNED TASKS | GET
  static Future assignedTasks() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.get("/tasks/assigned", 
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}
