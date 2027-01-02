import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class TasksService {
  // GET TASK LOOKUPS | GET
  static Future taskLookups() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.get(
      "/tasks/lookups",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // GET ASSIGNED TASKS | GET
  static Future assignedTasks() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.get(
      "/tasks/assigned",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // ADD WORK LOG TO TASK | POST
  static Future addWorkLog(String taskId, Map<String, dynamic> data) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.post(
      "/tasks/$taskId/work-logs",
      data: data,
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }

  // CREATE NEW TASK
  static Future createTask(Map<String, dynamic> data) async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.post(
      "/tasks",
      data: data,
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}
