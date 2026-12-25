import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/services/notifications/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthSessionController extends GetxController {
  static bool isDialogShowing = false;

  final storage = GetStorage();

  void showSessionExpiredDialog() {
if (isDialogShowing) {
  return;
}
    isDialogShowing = true;

    Get.dialog(
      PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Session Expired'),
          content: const Text(
            'Your session has expired. Please login again to continue.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await logout();
              },
              child: const Text('Logout and Login Again'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> logout() async {
    // Stop the hub, timers, and calls, then unregister the push token while
    // the access token is still valid.
    if (Get.isRegistered<ChatControllers>()) {
      try {
        await Get.find<ChatControllers>().stop();
      } catch (_) {}
    }
    try {
      await ChatNotificationService.unregisterDevice();
    } catch (_) {}
    await storage.remove('accessToken');
    await storage.remove('refreshToken');

    isDialogShowing = false;

    Get.offAllNamed('/login');
  }
}