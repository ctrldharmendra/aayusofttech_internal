import 'package:aayuemployeetracking/controllers/tasks/tasks_controller.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/widgets/dateInput/CustomDateField.dart';
import 'package:aayuemployeetracking/widgets/dropDown/CustomDropdownField.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateTaskView extends StatefulWidget {
  const CreateTaskView({super.key});

  @override
  State<CreateTaskView> createState() => _CreateTaskViewState();
}

class _CreateTaskViewState extends State<CreateTaskView> {
  final TasksController tasksController = Get.find<TasksController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tasksController.taskLookups.data == null &&
          !tasksController.isLoadingLookups.value) {
        tasksController.getTaskLookups();
      }
    });
  }

  List _listFromLookups(String key) {
    final data = tasksController.taskLookups.data;
    if (data is Map && data[key] is List) {
      return data[key] as List;
    }
    return const [];
  }

  String _selectedUserLabel(List assignees, List<String> ids) {
    if (ids.isEmpty) return 'Select Users';
    return ids.map((id) {
      final user = assignees.cast<dynamic>().firstWhere(
            (e) => e is Map && e['id']?.toString() == id,
            orElse: () => null,
          );
      if (user is Map) {
        return user['fullName']?.toString() ?? id;
      }
      return id;
    }).join(', ');
  }

  Future<void> _pickUsers(BuildContext context, List assignees) async {
    final selected = Set<String>.from(tasksController.selectedUserIds);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgMidBright,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Assigned Users',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOnBright,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        tasksController.selectedUserIds.assignAll(
                          selected.toList(),
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: assignees.map((item) {
                      final user = item is Map
                          ? Map<String, dynamic>.from(item)
                          : <String, dynamic>{};
                      final id = user['id']?.toString() ?? '';
                      final name = user['fullName']?.toString() ?? '';
                      final email = user['email']?.toString();
                      return CheckboxListTile(
                        value: selected.contains(id),
                        title: Text(
                          name,
                          style: const TextStyle(color: AppColors.textOnBright),
                        ),
                        subtitle: email != null
                            ? Text(
                                email,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              )
                            : null,
                        onChanged: (value) => setSheet(() {
                          if (value == true) {
                            selected.add(id);
                          } else {
                            selected.remove(id);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMidBright,
      appBar: AppBar(
        backgroundColor: AppColors.bgMidBright,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'New Task',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnBright,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.glassBorder),
        ),
      ),
      body: Obx(() {
        final isLoadingLookups = tasksController.isLoadingLookups.value;

        final projects = _listFromLookups('projects');
        final assignees = _listFromLookups('assignees');
        final statuses = _listFromLookups('statuses');

        final projectItems = projects
            .map((p) => (p is Map ? p['id']?.toString() : null))
            .whereType<String>()
            .toList();

        final statusItems = statuses
            .map((s) => (s is Map ? s['value']?.toString() : null))
            .whereType<String>()
            .toList();

        if (isLoadingLookups && projects.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project
              CustomDropdownField<String>(
                labelText: 'Project',
                hintText: 'Select Project',
                items: projectItems,
                value: tasksController.selectedProjectId.value,
                itemLabel: (id) {
                  final project = projects.cast<dynamic>().firstWhere(
                        (p) => p is Map && p['id']?.toString() == id,
                        orElse: () => null,
                      );
                  if (project is Map) {
                    return project['name']?.toString() ?? id;
                  }
                  return id;
                },
                onChanged: (value) {
                  tasksController.selectedProjectId.value = value;
                },
                onTap: () {
                  if (tasksController.taskLookups.data == null &&
                      !tasksController.isLoadingLookups.value) {
                    tasksController.getTaskLookups();
                  }
                },
              ),
              const SizedBox(height: 14),

              // Name
              CustomTextField(
                labelText: 'Name',
                hintText: 'Enter task name',
                controller: tasksController.taskNameController,
              ),
              const SizedBox(height: 14),

              // Description
              // CustomTextField(
              //   labelText: 'Description',
              //   hintText: 'Enter description',
              //   controller: tasksController.taskDescriptionController,
              // ),


                    TextFormField(
                controller: tasksController.taskDescriptionController,
                maxLines: 4,
                decoration: _inputDecoration(hintText: 'Enter description'),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textOnBright,
                ),
              ),
              const SizedBox(height: 14),



              // Assigned Users
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Text(
                      'Assigned Users',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOnBright2,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => _pickUsers(context, assignees),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgMidBright,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _selectedUserLabel(
                            assignees,
                            tasksController.selectedUserIds.toList(),
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: tasksController.selectedUserIds.isEmpty
                                ? AppColors.textMuted
                                : AppColors.textOnBright,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Assigned Date
              CustomDateField(
                labelText: 'Assigned Date',
                hintText: 'mm/dd/yyyy',
                value: tasksController.assignedDate.value,
                onChanged: (date) {
                  tasksController.assignedDate.value = date;
                },
              ),
              const SizedBox(height: 14),

              // Status
              CustomDropdownField<String>(
                labelText: 'Status',
                hintText: 'Select Status',
                items: statusItems,
                value: tasksController.selectedStatus.value,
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
                    tasksController.selectedStatus.value = value;
                  }
                },
              ),
              const SizedBox(height: 14),

              // Due Date
              CustomDateField(
                labelText: 'Due Date',
                hintText: 'mm/dd/yyyy',
                value: tasksController.dueDate.value,
                onChanged: (date) {
                  tasksController.dueDate.value = date;
                },
              ),
              const SizedBox(height: 22),

              // Save & Cancel buttons
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: tasksController.isLoading.value
                        ? null
                        : () async {
                            final ok = await tasksController.createTask();
                            if (ok) {
                              Get.snackbar(
                                'Success',
                                'Task created successfully',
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
                      backgroundColor: AppColors.orbPrimary,
                      foregroundColor: AppColors.textPrimary,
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
                      foregroundColor: AppColors.textOnBright2,
                      side: BorderSide(color: AppColors.glassBorder),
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






  InputDecoration _inputDecoration({
    String? hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.bgMidBright,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:  BorderSide(color: AppColors.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );
  }
