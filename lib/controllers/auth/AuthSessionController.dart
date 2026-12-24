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
    await storage.remove('accessToken');
    await storage.remove('refreshToken');

    isDialogShowing = false;

    Get.offAllNamed('/login');
  }
}