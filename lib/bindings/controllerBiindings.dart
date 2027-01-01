import 'package:aayuemployeetracking/controllers/attendence/attendence_controller.dart';
import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/controllers/leave/leave_controller.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_call_controller.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/controllers/projects/projects_controller.dart';
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/controllers/tasks/tasks_controller.dart';
import 'package:get/instance_manager.dart';

class Controllerbiindings extends Bindings {
  @override
  void dependencies() {
    Get.put<Authcontroller>(Authcontroller(), permanent: true);
    Get.put<Storagecontroller>(Storagecontroller(), permanent: true);

    Get.lazyPut<TasksController>(
      () => TasksController(),
      fenix: true,
    ); //;   ---> lazy put
    Get.lazyPut<LeaveController>(
      () => LeaveController(),
      fenix: true,
    ); //;   ---> lazy put
    Get.lazyPut<ProjectsController>(
      () => ProjectsController(),
      fenix: true,
    ); //;   ---> lazy put
    Get.put<ChatControllers>(ChatControllers(), permanent: true);
    Get.put<ChatCallController>(ChatCallController(), permanent: true);
    Get.put<AttendenceController>(AttendenceController(), permanent: true);
  }
}
