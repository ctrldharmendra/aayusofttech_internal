import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/models/auth/global_model.dart';
import 'package:aayuemployeetracking/services/tasks/task_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TasksController extends GetxController {
  var isLoading = false.obs;
  var isLoadingLookups = false.obs;
  final RxString validationError = ''.obs;

  var assignedTasks = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  var taskLookups = GlobalModelDart(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  // CREATE NEW TASK form state
  var selectedProjectId = RxnString();
  var selectedStatus = 'Pending'.obs;
  var selectedUserIds = <String>[].obs;
  var assignedDate = Rxn<DateTime>();
  var dueDate = Rxn<DateTime>();

  final TextEditingController taskNameController = TextEditingController();
  final TextEditingController taskDescriptionController =
      TextEditingController();

  // LOG WORK form state
  var workLogDate = Rxn<DateTime>();
  var workLogStatus = 'Pending'.obs;
  final TextEditingController workLogHoursController = TextEditingController();
  final TextEditingController workLogDescriptionController =
      TextEditingController();

  @override
  void onInit() {
    super.onInit();
    assignedDate.value = DateTime.now();
    selectedStatus.value = 'Pending';
    workLogDate.value = DateTime.now();
  }

  @override
  void onClose() {
    taskNameController.dispose();
    taskDescriptionController.dispose();
    workLogHoursController.dispose();
    workLogDescriptionController.dispose();
    super.onClose();
  }

  void resetWorkLogForm({String defaultStatus = 'Pending'}) {
    workLogDate.value = DateTime.now();
    workLogHoursController.clear();
    workLogDescriptionController.clear();
    workLogStatus.value = defaultStatus;
  }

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

  // GET TASK LOOKUPS
  Future getTaskLookups() async {
    try {
      isLoadingLookups(true);
      validationError.value = "";
      var response = await TasksService.taskLookups();

      if (response.data['success']) {
        taskLookups = GlobalModelDart.fromJson(response.data);
        update();

        // Default status to Pending if not set.
        if (selectedStatus.value.isEmpty) {
          selectedStatus.value = 'Pending';
        }

        // Default the picker to the current user when available.
        if (selectedUserIds.isEmpty) {
          final authController = Get.find<Authcontroller>();
          final currentUserId = authController.currentUser.value?.data?.userId;
          final assignees = _assignees;
          if (currentUserId != null &&
              assignees.any((u) => u['id']?.toString() == currentUserId)) {
            selectedUserIds.add(currentUserId);
          }
        }
      }
    } on DioException catch (e) {
      print(e);
      isLoadingLookups.value = false;
      validationError.value = e.message ?? "Something went wrong.";
    } finally {
      isLoadingLookups.value = false;
      update();
    }
  }

  List<Map<String, dynamic>> get _assignees {
    final data = taskLookups.data;
    if (data is Map && data['assignees'] is List) {
      return (data['assignees'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  // CREATE NEW TASK
  Future<bool> createTask() async {
    // Validation
    if (selectedProjectId.value == null ||
        selectedProjectId.value!.trim().isEmpty) {
      validationError.value = "Project is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    final name = taskNameController.text.trim();
    if (name.isEmpty) {
      validationError.value = "Name is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }
    if (name.length > 200) {
      validationError.value = "Name must be at most 200 characters.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    if (selectedUserIds.isEmpty) {
      validationError.value = "Select at least one user.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    try {
      isLoading(true);
      validationError.value = "";

      final data = <String, dynamic>{
        'projectId': selectedProjectId.value,
        'name': name,
        'assignedToUserIds': selectedUserIds.toList(),
        'status': selectedStatus.value.isNotEmpty
            ? selectedStatus.value
            : 'Pending',
      };

      final description = taskDescriptionController.text.trim();
      if (description.isNotEmpty) {
        data['description'] = description;
      }

      final ad = assignedDate.value ?? DateTime.now();
      data['assignedDate'] = _formatDate(ad);

      if (dueDate.value != null) {
        data['dueDate'] = _formatDate(dueDate.value!);
      }

      var response = await TasksService.createTask(data);

      if (response.data['success'] == true) {
        await getAssignedTasks();
        return true;
      } else {
        validationError.value =
            response.data['message']?.toString() ?? "Failed to create task.";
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

  // ADD WORK LOG TO TASK
  Future<bool> addWorkLog({
    required String taskId,
    required String status,
  }) async {
    final hoursText = workLogHoursController.text.trim().replaceAll(',', '.');
    final hours = double.tryParse(hoursText);
    if (hours == null || hours <= 0) {
      validationError.value = "Enter valid hours.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    final description = workLogDescriptionController.text.trim();
    if (description.isEmpty) {
      validationError.value = "Description is required.";
      Get.snackbar("Error", validationError.value);
      return false;
    }

    try {
      isLoading(true);
      validationError.value = "";

      final picked = workLogDate.value ?? DateTime.now();
      final now = DateTime.now();
      final workDate = DateTime.utc(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
        now.second,
        now.millisecond,
      );

      final selected = workLogStatus.value.trim();
      final data = <String, dynamic>{
        'workDate': workDate.toIso8601String(),
        'hours': hours % 1 == 0 ? hours.toInt() : hours,
        'description': description,
        'status': selected.isNotEmpty ? selected : status,
      };

      var response = await TasksService.addWorkLog(taskId, data);

      if (response.data['success'] == true) {
        await getAssignedTasks();
        return true;
      } else {
        validationError.value =
            response.data['message']?.toString() ?? "Failed to add work log.";
        Get.snackbar("Error", validationError.value);
        return false;
      }
    } on DioException catch (e) {
      print(e);
      validationError.value = e.message ?? "Something went wrong.";
      Get.snackbar("Error", validationError.value);
      return false;
    } finally {
      isLoading.value = false;
      update();
    }
  }

  String _formatDate(DateTime date) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }
}