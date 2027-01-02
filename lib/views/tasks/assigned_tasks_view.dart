import 'package:aayuemployeetracking/controllers/tasks/tasks_controller.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/views/tasks/create_task_view.dart';
import 'package:aayuemployeetracking/views/tasks/create_work_log_view.dart';
import 'package:aayuemployeetracking/widgets/skeletons/assigned_task_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// import 'create_log.dart';

class AssignedTasksView extends StatefulWidget {
  const AssignedTasksView({super.key});

  @override
  State<AssignedTasksView> createState() => _AssignedTasksViewState();
}

class _AssignedTasksViewState extends State<AssignedTasksView> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  static const String allStatus = 'All';
  static const List<String> statusFilters = [
    allStatus,
    'Pending',
    'In Progress',
    'On Hold',
    'Completed',
  ];

  String selectedStatus = allStatus;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Newest task first, based on the due date.
  DateTime? _taskDate(Map task) {
    final raw = task['dueDate'] ?? task['createdAt'] ?? task['updatedAt'];
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }

  List _applyFilter(List tasks) {
    final query = searchQuery.toLowerCase();

    final result = tasks.where((task) {
      final map = task is Map ? task : <String, dynamic>{};
      final name = (map['name'] ?? '').toString().toLowerCase();
      final project = (map['projectName'] ?? '').toString().toLowerCase();
      final status = (map['status'] ?? '').toString();

      final matchesSearch = name.contains(query) || project.contains(query);
      final matchesStatus =
          selectedStatus == allStatus || status == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    result.sort((a, b) {
      final dateA = _taskDate(a is Map ? a : {});
      final dateB = _taskDate(b is Map ? b : {});
      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;
      return dateB.compareTo(dateA);
    });

    return result;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return AppColors.success;
      case 'In Progress':
        return AppColors.primary;
      case 'On Hold':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
  }

  Color _statusBg(String status, AppPalette c) {
    switch (status) {
      case 'Completed':
        return c.successBg;
      case 'In Progress':
        return c.infoBg;
      case 'On Hold':
        return c.dangerBg;
      default:
        return c.warningBg;
    }
  }

  Widget _statusChips(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: Appsize.globalMainPadding),
        itemCount: statusFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = statusFilters[index];
          final isSelected = selectedStatus == status;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedStatus = status;
              });
            },
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected ? c.primaryStrong : c.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? c.primaryStrong : c.border,
                ),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : c.text,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GetBuilder<TasksController>(
      initState: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.find<TasksController>().getAssignedTasks();
        });
      },
      builder: (controller) {
        return Scaffold(
          backgroundColor: c.background,
          body: Container(
            child: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        Appsize.globalMainPadding,
                        16,
                        Appsize.globalMainPadding,
                        10,
                      ),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search tasks or projects...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    searchController.clear();
                                    setState(() {
                                      searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: c.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: c.primary),
                          ),
                        ),
                      ),
                    ),

                    _statusChips(context),

                    const SizedBox(height: 10),

                    Expanded(
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return const AssignedTasksSkeleton();
                        }

                        final List tasks = controller.assignedTasks.data is List
                            ? controller.assignedTasks.data
                            : [];

                        if (tasks.isEmpty) {
                          return const Center(
                            child: Text('No assigned tasks found'),
                          );
                        }

                        final filteredTasks = _applyFilter(tasks);

                        return RefreshIndicator(
                          onRefresh: controller.getAssignedTasks,
                          child: filteredTasks.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: const [
                                    SizedBox(height: 100),
                                    Center(
                                      child: Text('No matching tasks found'),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.all(
                                    Appsize.globalMainPadding,
                                  ),
                                  itemCount: filteredTasks.length,
                                  itemBuilder: (context, index) {
                                    final task = filteredTasks[index] is Map
                                        ? filteredTasks[index] as Map
                                        : <String, dynamic>{};
                                    final status = (task['status'] ?? 'Pending')
                                        .toString();

                                    return Card(
                                      color: c.surface,
                                      elevation: 0,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(color: c.border),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              task['name'] ?? 'Untitled Task',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: c.text,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              task['projectName'] ??
                                                  'No Project',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: c.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              task['description'] ?? '',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: c.text,
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.access_time,
                                                  size: 16,
                                                  color: AppColors.primary,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  '${task['hoursLogged'] ?? 0} Hours',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: _statusBg(status, c),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    status,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: _statusColor(
                                                        status,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 14),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton.icon(
                                                onPressed: () {
                                                  Get.to(
                                                    () => CreateWorkLogView(
                                                      task:
                                                          Map<String, dynamic>.from(
                                                            task,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons.add_task,
                                                  size: 18,
                                                ),
                                                label: const Text('Log Work'),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      c.primaryStrong,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 11,
                                                      ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        );
                      }),
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton(
                    heroTag: 'tasks_fab',
                    onPressed: () {
                      Get.to(() => CreateTaskView());
                    },
                    backgroundColor: c.primaryStrong,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
