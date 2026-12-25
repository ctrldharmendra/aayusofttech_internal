import 'dart:async';

import 'package:aayuemployeetracking/bindings/controllerBiindings.dart';
import 'package:aayuemployeetracking/controllers/auth/AuthSessionController.dart';
import 'package:aayuemployeetracking/routes/appPages.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/services/notifications/notification_service.dart';
import 'package:aayuemployeetracking/views/miscellaneous/splashView.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:requests_inspector/requests_inspector.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(AuthSessionController());

  // Prepare the high priority notification channels early so pushes and
  // incoming calls can show immediately.
  try {
    await ChatNotificationService.init();
    unawaited(ChatNotificationService.initFirebase());
  } catch (_) {}

  runApp(
    RequestsInspector(
      enabled: true,
      child: GetMaterialApp(
        initialBinding: Controllerbiindings(),
        home: SplashScreen(),
        initialRoute: Approutes.spalsh,
        getPages: Apppages.routes,
      ),
    ),
  );

}
