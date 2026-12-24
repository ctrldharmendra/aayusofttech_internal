
import 'package:aayuemployeetracking/controllers/tasks/tasks_controller.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/drawer/appDrawer.dart';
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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
        final List tasks = controller.assignedTasks.data is List
            ? controller.assignedTasks.data
            : [];

        final filteredTasks = tasks.where((task) {
          final name = (task['name'] ?? '').toString().toLowerCase();
          final project =
              (task['projectName'] ?? '').toString().toLowerCase();
          final query = searchQuery.toLowerCase();

          return name.contains(query) || project.contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.bgMidBright,
          appBar: AppBar(
            title: const Text('My Assigned Tasks'),
            backgroundColor: AppColors.appBarBg,
          ),
          drawer: const AppDrawer(),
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
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: AppColors.glassBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: AppColors.glassBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: Obx((){
                  if (controller.isLoading.value) {
                    return const AssignedTasksSkeleton();
                  }

                  final List tasks = controller.assignedTasks.data is List
                      ? controller.assignedTasks.data
                      : [];

                  final filteredTasks = tasks.where((task) {
                    final name = (task['name'] ?? '').toString().toLowerCase();
                    final project = (task['projectName'] ?? '').toString().toLowerCase();
                    final query = searchQuery.toLowerCase();

                    return name.contains(query) || project.contains(query);
                  }).toList();

                  if (tasks.isEmpty) {
                    return const Center(
                      child: Text('No assigned tasks found'),
                    );
                  }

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
                                      final task = filteredTasks[index];

                                      final isCompleted =
                                          task['status'] == 'Completed';

                                      return Card(
                                        color: Colors.white,
                                        elevation: 1,
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                                task['projectName'] ??
                                                    'No Project',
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
                                                  color:
                                                      AppColors.textOnBright2,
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
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: isCompleted
                                                          ? AppColors.successBg
                                                          : const Color(
                                                              0xFFFFF4E5,
                                                            ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        20,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      task['status'] ??
                                                          'Pending',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isCompleted
                                                            ? AppColors.success
                                                            : AppColors.warning,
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
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.primary,
                                                    foregroundColor:
                                                        Colors.white,
                                                    elevation: 0,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 11,
                                                    ),
                                                    shape:
                                                        RoundedRectangleBorder(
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
        );
      },
    );
  }
}
