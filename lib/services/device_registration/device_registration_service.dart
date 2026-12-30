import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class DeviceRegistrationService {
  static Future<void> registerCurrentDevice({String? overrideToken}) async {
    try {
      final token =
          overrideToken ?? await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('FCM token is null/empty');
        return;
      }

      final deviceInfo = DeviceInfoPlugin();
      String platform = 'unknown';
      String deviceModel = 'unknown';

      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        platform = 'android';
        deviceModel = '${android.brand} ${android.model}';
      } else if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        platform = 'ios';
        deviceModel = ios.utsname.machine;
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;

      final accessToken = Get.find<Storagecontroller>().getAccessToken();

      await Apiconnect.dio.post(
        '/devices', // api endpoint to register device
        data: {
          'pushToken': token,
          'platform': platform,
          'deviceModel': deviceModel,
          'appVersion': appVersion,
        },
        options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
      );
      // print("${token} token");
      // print("${platform} platform");
      // print("${deviceModel} deviceModel");
      // debugPrint('Device registered: $platform | $deviceModel | $appVersion');
    } catch (e) {
      debugPrint('Device registration failed: $e');
    }
  }

  static void listenToTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      registerCurrentDevice(overrideToken: newToken);
    });
  }
}
