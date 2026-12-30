import 'package:aayuemployeetracking/controllers/tasks/tasks_controller.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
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

  Color _statusBg(String status) {
    switch (status) {
      case 'Completed':
        return AppColors.successBg;
      case 'In Progress':
        return const Color(0xFFE8F0FE);
      case 'On Hold':
        return const Color(0xFFFDECEC);
      default:
        return const Color(0xFFFFF4E5);
    }
  }

  Widget _statusChips() {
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
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.glassBorder,
                ),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textOnBright,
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
    return GetBuilder<TasksController>(
      initState: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.find<TasksController>().getAssignedTasks();
        });
      },
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.bgMidBright,
          body: Column(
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
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: AppColors.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
              ),

              _statusChips(),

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
                    return const Center(child: Text('No assigned tasks found'));
                  }

                  final filteredTasks = _applyFilter(tasks);

                  return RefreshIndicator(
                    onRefresh: controller.getAssignedTasks,
                    child: filteredTasks.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 100),
                              Center(child: Text('No matching tasks found')),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.all(Appsize.globalMainPadding),
                            itemCount: filteredTasks.length,
                            itemBuilder: (context, index) {
                              final task = filteredTasks[index] is Map
                                  ? filteredTasks[index] as Map
                                  : <String, dynamic>{};
                              final status =
                                  (task['status'] ?? 'Pending').toString();

                              return Card(
                                color: Colors.white,
                                elevation: 1,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: AppColors.glassBorder,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task['name'] ?? 'Untitled Task',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textOnBright,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        task['projectName'] ?? 'No Project',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        task['description'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textOnBright2,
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
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _statusBg(status),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: _statusColor(status),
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
                                            // Get.to(
                                            //   () => CreateLog(),
                                            //   arguments: task['id'],
                                            // );
                                          },
                                          icon: const Icon(
                                            Icons.add_task,
                                            size: 18,
                                          ),
                                          label: const Text('Log Work'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 11,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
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
        );
      },
    );
  }
}
