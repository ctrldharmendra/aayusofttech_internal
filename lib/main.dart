import 'package:aayuemployeetracking/bindings/controllerBiindings.dart';
import 'package:aayuemployeetracking/controllers/auth/AuthSessionController.dart';
import 'package:aayuemployeetracking/controllers/theme/theme_controller.dart';
import 'package:aayuemployeetracking/routes/appPages.dart';
import 'package:aayuemployeetracking/services/notifications/notification_service.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/views/auth/loginView.dart';
import 'package:aayuemployeetracking/layouts/main_layout.dart';
import 'package:aayuemployeetracking/views/miscellaneous/splashView.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:requests_inspector/requests_inspector.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(AuthSessionController());
  final themeController = Get.put(ThemeController(), permanent: true);

  // Prepare the high priority notification channels early so pushes and
  // incoming calls can show immediately.
  try {
    await ChatNotificationService.init();
    // Register the FCM background handler before the app starts so call
    // alerts can still be shown after the app is cleared from recents.
    await ChatNotificationService.initFirebase();
  } catch (_) {}

  final storage = GetStorage();
  final onboardingDone = storage.read('onboardingDone') == true;
  final hasToken = (storage.read('accessToken')?.toString() ?? '').isNotEmpty;

  Widget home;
  if (!onboardingDone) {
    home = SplashScreen();
  } else if (hasToken) {
    home = const MainLayout();
  } else {
    home = Loginview();
  }

  runApp(
    RequestsInspector(
      enabled: true,
      child: Obx(
        () => GetMaterialApp(
          initialBinding: Controllerbiindings(),
          home: home,
          getPages: Apppages.routes,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeController.themeMode.value,
        ),
      ),
    ),
  );

}
