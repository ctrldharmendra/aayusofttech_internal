import 'package:aayuemployeetracking/models/auth/global_model.dart';
import 'package:aayuemployeetracking/services/leave/leave_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveController extends GetxController {
  var isLoading = false.obs;
  final RxString validationError = ''.obs;

  var leaveRequests = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  var leaveStatuses = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  var leaveTypes = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  // Filter
  var selectedStatusFilter = 'All'.obs;

  // Apply form state
  var selectedLeaveTypeId = RxnString();
  var fromDate = Rxn<DateTime>();
  var toDate = Rxn<DateTime>();
  var session = 'Full'.obs;

  final TextEditingController reasonController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    fromDate.value = now;
    toDate.value = now;
    session.value = 'Full';
  }

  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }

  // GET LEAVE STATUSES
  Future getLeaveStatuses() async {
    try {
      validationError.value = "";
      var response = await LeaveService.leaveStatuses();
      if (response.data['success'] == true) {
        leaveStatuses = GlobalModelDart.fromJson(response.data);
        update();
      }
    } on DioException catch (e) {
      print(e);
      validationError.value = e.message ?? "Something went wrong.";
    } finally {
      update();
    }
  }

  // GET LEAVE REQUESTS
  Future getLeaveRequests({String? status}) async {
    try {
      isLoading(true);
      validationError.value = "";
      final filter = status ?? selectedStatusFilter.value;
      var response = await LeaveService.leaveRequests(
        status: filter == 'All' ? null : filter,
      );

      if (response.data['success'] == true) {
        leaveRequests = GlobalModelDart.fromJson(response.data);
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

  // GET LEAVE TYPES
  Future getLeaveTypes() async {
    try {
      validationError.value = "";
      var response = await LeaveService.leaveTypes();
      if (response.data['success'] == true) {
        leaveTypes = GlobalModelDart.fromJson(response.data);
        update();
      }
    } on DioException catch (e) {
      print(e);
      validationError.value = e.message ?? "Something went wrong.";
    } finally {
      update();
    }
  }

  // CANCEL LEAVE
  Future<bool> cancelLeave(String id) async {
    try {
      isLoading(true);
      validationError.value = "";
      var response = await LeaveService.cancelLeave(id);
      if (response.data['success'] == true) {
        await getLeaveRequests();
        return true;
      } else {
        validationError.value =
            response.data['message']?.toString() ?? "Failed to cancel leave.";
        Get.snackbar("Error", validationError.value);
        return false;
      }
    } on DioException catch (e) {
      print(e);
      isLoading.value = false;
      validationError.value = e.message ?? "Something went wrong.";
      Get.snackbar("Error", validationError.value);
      return false;
    } finally {
      isLoading.value = false;
      update();
    }
  }

  // APPLY LEAVE
  Future<bool> applyLeave() async {
    if (selectedLeaveTypeId.value == null ||
        selectedLeaveTypeId.value!.trim().isEmpty) {
      validationError.value = "Leave type is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    if (fromDate.value == null) {
      validationError.value = "From date is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }
    if (toDate.value == null) {
      validationError.value = "To date is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    final isHalf = session.value == 'FirstHalf' ||
        session.value == 'SecondHalf';
    if (isHalf && !_sameDay(fromDate.value!, toDate.value!)) {
      validationError.value = "Half day leave requires same from and to date.";
      Get.snackbar("Error", validationError.value);
      return false;
    }
    if (toDate.value!.isBefore(fromDate.value!)) {
      validationError.value = "To date cannot be before from date.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    final reason = reasonController.text.trim();
    if (reason.isEmpty) {
      validationError.value = "Reason is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    try {
      isLoading(true);
      validationError.value = "";

      final data = <String, dynamic>{
        'leaveTypeId': selectedLeaveTypeId.value,
        'fromDate': _formatDate(fromDate.value!),
        'toDate': _formatDate(toDate.value!),
        'reason': reason,
        'session': session.value,
      };

      var response = await LeaveService.applyLeave(data);

      if (response.data['success'] == true) {
        await getLeaveRequests();
        return true;
      } else {
        validationError.value =
            response.data['message']?.toString() ?? "Failed to apply leave.";
        Get.snackbar("Error", validationError.value);
        return false;
      }
    } on DioException catch (e) {
      print(e);
      isLoading.value = false;
      validationError.value = e.message ?? "Something went wrong.";
      Get.snackbar("Error", validationError.value);
      return false;
    } finally {
      isLoading.value = false;
      update();
    }
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDate(DateTime date) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }
}