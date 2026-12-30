import 'package:aayuemployeetracking/models/auth/global_model.dart';
import 'package:aayuemployeetracking/services/attendence/attendence_services.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class AttendenceController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString validationError = ''.obs;

  final Rxn<GlobalModelDart> summaryOfUser = Rxn<GlobalModelDart>();
  final Rxn<GlobalModelDart> attendenceOfUser = Rxn<GlobalModelDart>();

  // USER SUMMARY
  Future<void> userSummary() async {
    try {
      isLoading.value = true;
      validationError.value = '';
      final response = await AttendenceServices.userSummary();

      if (response.data['success'] == true) {
        summaryOfUser.value = GlobalModelDart.fromJson(response.data);
      }
    } on DioException catch (e) {
      debugPrint('STATUS: ${e.response?.statusCode}');
      validationError.value = e.message ?? 'Failed to load summary';
    } finally {
      isLoading.value = false;
    }
  }

  // ATTENDENCE OF ONE MONTH
  Future<void> attendenceOfOneMonth() async {
    try {
      isLoading.value = true;
      validationError.value = '';
      final response = await AttendenceServices.attendenceOfOneMonth();

      if (response.data['success'] == true) {
        attendenceOfUser.value = GlobalModelDart.fromJson(response.data);
      }
    } on DioException catch (e) {
      debugPrint('STATUS: ${e.response?.statusCode}');
      validationError.value = e.message ?? 'Failed to load attendence';
    } finally {
      isLoading.value = false;
    }
  }
}
