
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/models/auth/authModel.dart';
import 'package:aayuemployeetracking/models/auth/global_model.dart';
import 'package:aayuemployeetracking/models/auth/loginModel.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/services/auth/authService.dart';
import 'package:aayuemployeetracking/services/tasks/task_service.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/views/home/home.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TasksController extends GetxController {
  var isLoading = false.obs;
  final RxString validationError = ''.obs;

  // final currentUser =
  //     Rxn<AuthMeModel>(); // Holds the /auth/me response reactively

  var assignedTasks = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );



  // GET ASSIGNED TASKs
  Future getAssignedTasks() async {

    try {

      isLoading(true);
      validationError.value = "";
      var response = await TasksService.assignedTasks();

      if (response.data['success']) {
        assignedTasks = GlobalModelDart.fromJson(response.data);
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


