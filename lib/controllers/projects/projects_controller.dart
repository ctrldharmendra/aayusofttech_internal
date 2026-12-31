import 'package:aayuemployeetracking/models/auth/global_model.dart';
import 'package:aayuemployeetracking/services/projects/project_services.dart';
import 'package:aayuemployeetracking/services/tasks/task_service.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class ProjectsController extends GetxController {
  var isLoading = false.obs;
  final RxString validationError = ''.obs;
  var projects = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  // GET MY PROJECTS
  Future getMyProjects() async {
    try {
      isLoading(true);
      validationError.value = "";
      var response = await ProjectsService.myProjects();

      if (response.data['success']) {
        projects = GlobalModelDart.fromJson(response.data);
        update();
      }
    } on DioException catch (e) {
      print(e);
      isLoading.value = false;
      validationError.value = e.message ?? "Something went wrong.";
    } finally {
      isLoading.value = false;
      update();
    }
  }
}

// final List projects = (projectsController.projects.data as List?) ?? [];
