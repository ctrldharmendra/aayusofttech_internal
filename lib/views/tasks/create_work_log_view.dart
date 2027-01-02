import 'package:aayuemployeetracking/controllers/tasks/tasks_controller.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/widgets/dateInput/CustomDateField.dart';
import 'package:aayuemployeetracking/widgets/dropDown/CustomDropdownField.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateWorkLogView extends StatefulWidget {
  final Map task;

  const CreateWorkLogView({super.key, required this.task});

  @override
  State<CreateWorkLogView> createState() => _CreateWorkLogViewState();
}

class _CreateWorkLogViewState extends State<CreateWorkLogView> {
  final TasksController tasksController = Get.find<TasksController>();

  @override
  void initState() {
    super.initState();
    final status = (widget.task['status'] ?? 'Pending').toString();
    tasksController.resetWorkLogForm(defaultStatus: status);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tasksController.taskLookups.data == null &&
          !tasksController.isLoadingLookups.value) {
        tasksController.getTaskLookups();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final taskName = (widget.task['name'] ?? 'Untitled Task').toString();
    final taskId = (widget.task['id'] ?? '').toString();
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Log Work',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: c.border),
        ),
      ),
      body: Obx(() {
        final isLoadingLookups = tasksController.isLoadingLookups.value;
        final statuses = () {
          final data = tasksController.taskLookups.data;
          if (data is Map && data['statuses'] is List) {
            return data['statuses'] as List;
          }
          return const [];
        }();
        final loadedStatusItems = statuses
            .map((s) => (s is Map ? s['value']?.toString() : null))
            .whereType<String>()
            .toList();
        final statusItems = loadedStatusItems.isNotEmpty
            ? loadedStatusItems
            : const ['Pending', 'In Progress', 'On Hold', 'Completed'];

        if (isLoadingLookups && loadedStatusItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Task name
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Task',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      taskName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Work date
              CustomDateField(
                labelText: 'Work Date',
                hintText: 'mm/dd/yyyy',
                value: tasksController.workLogDate.value,
                onChanged: (date) {
                  tasksController.workLogDate.value = date;
                },
              ),
              const SizedBox(height: 14),

              // Hours
              CustomTextField(
                labelText: 'Hours',
                hintText: 'Enter hours',
                controller: tasksController.workLogHoursController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 14),

              // Status
              CustomDropdownField<String>(
                labelText: 'Status',
                hintText: 'Select Status',
                items: statusItems,
                value: statusItems.contains(tasksController.workLogStatus.value)
                    ? tasksController.workLogStatus.value
                    : null,
                itemLabel: (value) {
                  final status = statuses.cast<dynamic>().firstWhere(
                        (s) => s is Map && s['value']?.toString() == value,
                        orElse: () => null,
                      );
                  if (status is Map) {
                    return status['label']?.toString() ?? value;
                  }
                  return value;
                },
                onChanged: (value) {
                  if (value != null) {
                    tasksController.workLogStatus.value = value;
                  }
                },
              ),
              const SizedBox(height: 14),

              // Description
              TextFormField(
                controller: tasksController.workLogDescriptionController,
                maxLines: 4,
                style: TextStyle(fontSize: 14, color: c.text),
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter work description',
                  hintStyle: TextStyle(fontSize: 13, color: c.textMuted),
                  filled: true,
                  fillColor: c.surfaceAlt,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.primaryStrong, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.dangerBg),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Save & Cancel buttons
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: tasksController.isLoading.value
                        ? null
                        : () async {
                            if (taskId.isEmpty) {
                              Get.snackbar('Error', 'Task id is missing.');
                              return;
                            }
                            final ok = await tasksController.addWorkLog(
                              taskId: taskId,
                              status: (widget.task['status'] ?? 'Pending')
                                  .toString(),
                            );
                            if (ok) {
                              Get.snackbar(
                                'Success',
                                'Work log added successfully',
                                backgroundColor: Colors.green.shade100,
                                colorText: Colors.green.shade900,
                              );
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            }
                          },
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text('Save'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.primaryStrong,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => Navigator.maybePop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textSecondary,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}
