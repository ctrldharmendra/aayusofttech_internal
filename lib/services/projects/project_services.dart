import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class ProjectsService {
  // GET MY PROJECTS
  static Future myProjects() async {
    final storageController = Get.find<Storagecontroller>();
    final accessToken = storageController.getAccessToken();
    var response = await Apiconnect.dio.get(
      "/projects/assigned",
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return response;
  }
}
