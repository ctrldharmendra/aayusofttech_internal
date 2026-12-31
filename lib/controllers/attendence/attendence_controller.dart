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

  // ATTENDENCE OF ONE MONTH ADN WEEK
  final selectedRange = AttendanceRange.week.obs;
  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  (String from, String to) _resolveDates(AttendanceRange range) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysBack = range == AttendanceRange.week ? 7 : 30;
    final fromDate = today.subtract(Duration(days: daysBack));
    return (_formatDate(fromDate), _formatDate(today));
  }

  Future<void> attendenceOfOneMonth({AttendanceRange? range}) async {
    try {
      final targetRange = range ?? selectedRange.value;
      selectedRange.value = targetRange;

      final (from, to) = _resolveDates(targetRange);

      isLoading.value = true;
      validationError.value = '';

      final response = await AttendenceServices.attendenceOfRange(
        from: from,
        to: to,
      );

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
