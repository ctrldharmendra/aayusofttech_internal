import 'package:aayuemployeetracking/layouts/main_layout.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/views/auth/changePasswordView.dart';
import 'package:aayuemployeetracking/views/auth/forgotPassView.dart';
import 'package:aayuemployeetracking/views/auth/loginView.dart';
import 'package:aayuemployeetracking/views/home/home.dart';
import 'package:aayuemployeetracking/views/miscellaneous/onboarding_view.dart';
import 'package:aayuemployeetracking/views/miscellaneous/splashView.dart';
import 'package:aayuemployeetracking/views/profile/update_profile_view.dart';
import 'package:aayuemployeetracking/views/tasks/assigned_tasks_view.dart';
import 'package:aayuemployeetracking/views/tasks/create_task_view.dart';
import 'package:get/get.dart';

class Apppages {
  static var routes = [
    GetPage(name: Approutes.spalsh, page: () => SplashScreen()),
    GetPage(name: Approutes.onboarding, page: () => const OnboardingView()),
    GetPage(name: Approutes.login, page: () => Loginview()),
    GetPage(name: Approutes.changePassword, page: () => Changepasswordview()),
    GetPage(name: Approutes.forgotPassword, page: () => forgotPassView()),
    GetPage(name: Approutes.updateProfile, page: () => UpdateProfile()),
    GetPage(name: Approutes.home, page: () => Home()),
    GetPage(name: Approutes.assignedTasks, page: () => AssignedTasksView()),
    GetPage(name: Approutes.createTask, page: () => CreateTaskView()),
    GetPage(name: Approutes.home, page: () => const MainLayout()),
  ];
}
