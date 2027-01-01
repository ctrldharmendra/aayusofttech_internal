import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';

/// High priority channel for chat messages.
///
/// The `_v2` suffix creates a fresh channel so Android picks up the custom
/// `message.mp3` sound instead of keeping the old default channel sound.
const String kChatMessageChannelId = 'chat_messages_high_v2';

/// High priority channel for incoming calls pushed from the server.
const String kChatCallChannelId = 'chat_calls_high_v2';

/// Call alert used when the app itself loops `ring.mp3`, so the notification
/// does not play a second overlapping ring sound.
const String kChatCallLocalChannelId = 'chat_calls_local_v2';

/// Action ids for the incoming call notification buttons.
const String kCallActionAccept = 'accept';
const String kCallActionDecline = 'decline';

/// Same base URL as [Apiconnect]. Used from the background isolate where the
/// app's cached Dio instance is not available.
const String _kCallApiBaseUrl =
    'https://softtechtask.gyanbato.com/Api/v1';

/// Data carried by a notification tap.
class ChatNotificationTap {
  final String event;
  final String conversationId;
  final String messageId;
  final Map<String, dynamic> call;
  final Map<String, dynamic> raw;

  /// Action button id for call notifications ('accept' or 'decline').
  /// Empty when the notification itself was tapped.
  final String actionId;

  const ChatNotificationTap({
    required this.event,
    required this.conversationId,
    required this.messageId,
    required this.call,
    required this.raw,
    this.actionId = '',
  });
}

/// Top level FCM background handler. Must be a top level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Register plugins in this background isolate. Without this the local
  // notification plugin is unavailable and call alerts are not shown when the
  // app was cleared from the recent apps list.
  try {
    DartPluginRegistrant.ensureInitialized();
  } catch (_) {}
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // Firebase options are not configured on this build.
  }
  await ChatNotificationService.logPushDebug(
    'background message id=${message.messageId} '
    'hasNotification=${message.notification != null} '
    'title=${message.notification?.title} '
    'data=${_truncate(message.data.toString())}',
  );
  final parsed = ChatNotificationService.parseRemoteMessage(message);
  final isCall = ChatNotificationService.isCallEvent(parsed.event);
  // A visible FCM notification is already shown by Android on the high
  // priority default channel. Calls still need our local alert with the
  // Answer and Decline buttons.
  if (message.notification != null && !isCall) return;
  await ChatNotificationService.showFromRemoteMessage(message);
  await ChatNotificationService.logPushDebug(
    'background handled event=${parsed.event} isCall=$isCall',
  );
}

/// Top level handler for notification action buttons pressed while the app is
/// in the background or was cleared from recents.
@pragma('vm:entry-point')
void notificationActionBackgroundHandler(NotificationResponse response) {
  ChatNotificationService.handleBackgroundAction(response);
}

class ChatNotificationService {
  ChatNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static bool _firebaseReady = false;
  static bool _handlersBound = false;
  static int? _lastCallNotificationId;

  /// Called when the user taps a local notification or an FCM notification.
  static void Function(ChatNotificationTap tap)? onTap;

  /// Returns true when a foreground push must not show a notification, for
  /// example when that chat is already open on screen.
  static bool Function(String event, String conversationId)? shouldSuppress;

  static ChatNotificationTap? _pendingTap;

  // ------------------------------------------------------------- SETUP

  static Future<void> init() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );
    try {
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _handleLocalResponse,
        onDidReceiveBackgroundNotificationResponse:
            notificationActionBackgroundHandler,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Notification init failed: $e');
      await logPushDebug('init failed: $e');
    }
    await _createChannels();
    await _checkLaunchDetails();
  }

  static Future<void> _createChannels() async {
    if (!Platform.isAndroid) return;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          kChatMessageChannelId,
          'Chat messages',
          description: 'High priority alerts for new chat messages.',
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('message'),
          enableVibration: true,
          showBadge: true,
          audioAttributesUsage: AudioAttributesUsage.notification,
        ),
      );
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          kChatCallChannelId,
          'Incoming calls',
          description: 'High priority alerts for incoming voice calls.',
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('ring'),
          enableVibration: true,
          showBadge: true,
          audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        ),
      );
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          kChatCallLocalChannelId,
          'Incoming calls (in app)',
          description: 'Full screen call alert while the app plays ring.mp3.',
          importance: Importance.max,
          playSound: false,
          enableVibration: true,
          showBadge: true,
          audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        ),
      );
    } catch (e) {
      debugPrint('Notification channel failed: $e');
    }
  }

  static Future<void> _checkLaunchDetails() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp == true) {
        final response = details?.notificationResponse;
        final payload = response?.payload;
        if (payload != null && payload.isNotEmpty) {
          _dispatchTapPayload(payload, actionId: response?.actionId ?? '');
        }
      }
    } catch (_) {}
  }

  /// Writes a line to the push debug log file so a test device can show
  /// whether a killed-app call push reached the background handler.
  static Future<void> logPushDebug(String line) async {
    try {
      if (!Platform.isAndroid) return;
      final dir = await getExternalStorageDirectory();
      if (dir == null) return;
      final file = File('${dir.path}/fcm_debug.log');
      final stamp = DateTime.now().toIso8601String();
      String old = '';
      if (await file.exists()) {
        old = await file.readAsString();
      }
      final lines = '$old\n$stamp $line'.trim().split('\n');
      final tail = lines.length > 100
          ? lines.sublist(lines.length - 100)
          : lines;
      await file.writeAsString(tail.join('\n'));
    } catch (_) {}
  }

  /// True when the event name refers to a voice call.
  static bool isCallEvent(String event) {
    final e = event.toLowerCase();
    if (e.isEmpty) return false;
    return e.contains('call');
  }

  /// Handles Answer/Decline buttons pressed from the background isolate.
  static Future<void> handleBackgroundAction(
    NotificationResponse response,
  ) async {
    try {
      DartPluginRegistrant.ensureInitialized();
    } catch (_) {}
    final actionId = (response.actionId ?? '').toLowerCase();
    final map = response.payload == null || response.payload!.isEmpty
        ? <String, dynamic>{}
        : _asMap(response.payload);
    final callMap = _asMap(map['call']).isNotEmpty
        ? _asMap(map['call'])
        : (_asMap(map['payload']).isNotEmpty
            ? _asMap(map['payload'])
            : map);
    final callId = _callId(callMap);
    await logPushDebug(
      'background action=$actionId callId=$callId payload=${_truncate(map.toString())}',
    );
    // Drop the alert at once so the ring stops and the UI leaves the shade.
    await cancelCallNotification(callId.isEmpty ? null : callId);
    if (actionId == kCallActionDecline && callId.isNotEmpty) {
      await _rejectCallInBackground(callId);
    }
    // Answer is handled when the app opens and consumes the pending tap.
  }

  static Future<void> _rejectCallInBackground(String callId) async {
    try {
      await GetStorage.init();
      final token = GetStorage().read('accessToken')?.toString() ?? '';
      final dio = Dio(
        BaseOptions(
          baseUrl: _kCallApiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
        ),
      );
      final options = Options(
        headers: {
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );
      await dio.post(
        '/chat/calls/$callId/status',
        data: {'status': 'Rejected'},
        options: options,
      );
      try {
        await dio.post(
          '/chat/calls/$callId/signals',
          data: {'signalType': 'hangup', 'payload': '{}'},
          options: options,
        );
      } catch (_) {}
    } catch (e) {
      debugPrint('Background call decline failed: $e');
    }
  }

  /// Initializes Firebase Cloud Messaging. Safe to call when Firebase is not
  /// configured on the device; the app falls back to local notifications.
  static Future<void> initFirebase() async {
    if (_firebaseReady) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase not configured: $e');
      return;
    }
    if (!_handlersBound) {
      _handlersBound = true;
      try {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
      } catch (_) {}
    }
    final messaging = FirebaseMessaging.instance;
    try {
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (_) {}
    try {
      messaging.onTokenRefresh.listen((token) {
        if (token.trim().isNotEmpty) {
          unawaited(registerDevice(token.trim()));
        }
      });
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteTap);
      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        _handleRemoteTap(initial);
      }
    } catch (e) {
      debugPrint('Messaging listener failed: $e');
    }
  }

  /// Requests notification permission on Android 13+ and iOS.
  static Future<void> requestPermission() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.requestNotificationsPermission();
      await android?.requestFullScreenIntentPermission();
    } catch (_) {}
    if (_firebaseReady) {
      try {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
      } catch (_) {}
    }
  }

  /// Gets the FCM token, stores it, and registers it with the API.
  static Future<void> registerTokenIfAvailable() async {
    if (!_firebaseReady) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        await registerDevice(token.trim());
      }
    } catch (e) {
      debugPrint('FCM token unavailable: $e');
    }
  }

  static Future<void> registerDevice(String pushToken) async {
    try {
      if (Get.isRegistered<Storagecontroller>()) {
        final accessToken =
            Get.find<Storagecontroller>().getAccessToken() ?? '';
        if (accessToken.isEmpty) return;
      } else {
        return;
      }

      // writing pushtoken after login in storage
      final box = GetStorage();
      await box.write('pushToken', pushToken);
      final platform = Platform.isAndroid
          ? 'Android'
          : Platform.isIOS
          ? 'iOS'
          : Platform.operatingSystem;
      await Apiconnect.dio.post(
        '/devices',
        data: {
          'pushToken': pushToken,
          'platform': platform,
          'deviceModel': Platform.operatingSystem,
          'appVersion': '1.0.0',
        },
      );
    } catch (e) {
      debugPrint('Device register failed: $e');
    }
  }

  /// Unregisters this device on logout. Call before clearing the token.
  // static Future<void> unregisterDevice() async {
  //   try {
  //     final box = GetStorage();
  //     final token = box.read('pushToken')?.toString();
  //     if (token != null && token.trim().isNotEmpty) {
  //       try {
  //         await Apiconnect.dio.post(
  //           '/devices/unregister',
  //           data: {'pushToken': token.trim()},
  //         );
  //       } catch (_) {}
  //     }
  //     await box.remove('pushToken');
  //   } catch (_) {}
  // }

  static Future<void> unregisterDevice() async {
    try {
      final box = GetStorage();
      String? token = box.read('pushToken')?.toString();

      if (token == null || token.trim().isEmpty) {
        token = await FirebaseMessaging.instance.getToken();
      }

      if (token != null && token.trim().isNotEmpty) {
        try {
          await Apiconnect.dio.post(
            '/devices/unregister',
            data: {'pushToken': token.trim()},
          );
        } catch (_) {}
      }

      await box.remove('pushToken');
    } catch (_) {}
  }
  // --------------------------------------------------------- REMOTE PUSHES

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    await logPushDebug(
      'foreground message id=${message.messageId} '
      'hasNotification=${message.notification != null} '
      'title=${message.notification?.title} '
      'data=${_truncate(message.data.toString())}',
    );
    final parsed = parseRemoteMessage(message);
    final check = shouldSuppress;
    if (check != null && check(parsed.event, parsed.conversationId)) {
      return;
    }
    await showFromRemoteMessage(message);
  }

  static void _handleRemoteTap(RemoteMessage message) {
    final parsed = parseRemoteMessage(message);
    final tap = ChatNotificationTap(
      event: parsed.event,
      conversationId: parsed.conversationId,
      messageId: parsed.messageId,
      call: parsed.call,
      raw: {...Map<String, dynamic>.from(message.data), ...parsed.payload},
    );
    _deliverTap(tap);
  }

  static Future<void> showFromRemoteMessage(RemoteMessage message) async {
    final parsed = parseRemoteMessage(message);
    final isCall = isCallEvent(parsed.event) || parsed.call.isNotEmpty;
    final isMessage =
        parsed.event == 'messageReceived' ||
        parsed.event == 'inboxUpdated' ||
        parsed.event == 'chatMessage' ||
        parsed.event.isEmpty;
    if (!isCall && !isMessage) return;

    // Only a ringing call creates a call alert; skip active/ended updates.
    if (isCall) {
      final e = parsed.event.toLowerCase();
      final status = (parsed.call['status'] ?? '')
          .toString()
          .toLowerCase();
      final shouldRing = e == 'incomingcall' ||
          status == 'ringing' ||
          (status.isEmpty && e != 'callupdated');
      if (!shouldRing) {
        // The call is no longer ringing (answered, declined, ended or
        // missed). Drop the alert so the phone stops showing the calling
        // screen and stops the ring sound, even when the app was cleared
        // from recents and only this push reaches the device.
        await cancelCallNotification(_callId(parsed.call));
        return;
      }
    }
    String title;
    String body;
    if (isCall) {
      final caller =
          parsed.payload['callerName']?.toString() ??
          parsed.call['callerName']?.toString() ??
          message.notification?.title ??
          'Someone';
      title = message.notification?.title ?? 'Incoming call';
      body = message.notification?.body ?? '$caller is calling you';
    } else {
      title =
          message.notification?.title ??
          parsed.payload['authorName']?.toString() ??
          parsed.payload['conversationTitle']?.toString() ??
          'New message';
      body =
          message.notification?.body ??
          parsed.payload['preview']?.toString() ??
          parsed.payload['body']?.toString() ??
          'You have a new message';
    }

    final encoded = jsonEncode({
      'event': parsed.event,
      'conversationId': parsed.conversationId,
      'messageId': parsed.messageId,
      'call': parsed.call,
      'payload': parsed.payload,
    });
    // Message alerts use one id per conversation, the same id
    // `cancelMessageNotification` removes, so opening the chat clears it.
    await showLocalNotification(
      id: _stableId(
        parsed.call['id']?.toString().isNotEmpty == true
            ? 'call_${parsed.call['id']}'
            : (parsed.conversationId.isNotEmpty
                  ? 'chat_${parsed.conversationId}'
                  : 'msg_${parsed.messageId}'),
      ),
      title: title,
      body: body,
      isCall: isCall,
      payload: encoded,
    );
  }

  static Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    required bool isCall,
    required String payload,
    bool callSound = true,
  }) async {
    if (!_initialized) {
      await init();
    }
    final heading = isCall ? title : brandedTitle(title);
    try {
      final androidDetails = isCall
          ? AndroidNotificationDetails(
              callSound ? kChatCallChannelId : kChatCallLocalChannelId,
              callSound ? 'Incoming calls' : 'Incoming calls (in app)',
              channelDescription: 'High priority alerts for incoming calls.',
              importance: Importance.max,
              priority: Priority.high,
              playSound: callSound,
              sound: callSound
                  ? const RawResourceAndroidNotificationSound('ring')
                  : null,
              enableVibration: true,
              vibrationPattern: Int64List.fromList(const [
                0,
                800,
                400,
                800,
                400,
                1500,
              ]),
              visibility: NotificationVisibility.public,
              category: AndroidNotificationCategory.call,
              fullScreenIntent: true,
              ongoing: true,
              autoCancel: false,
              color: const Color(0xFF2563EB),
              largeIcon: const DrawableResourceAndroidBitmap('ic_launcher'),
              actions: const <AndroidNotificationAction>[
                AndroidNotificationAction(
                  kCallActionDecline,
                  'Decline',
                  titleColor: Color(0xFFEF4444),
                  cancelNotification: true,
                  showsUserInterface: false,
                ),
                AndroidNotificationAction(
                  kCallActionAccept,
                  'Answer',
                  titleColor: Color(0xFF2563EB),
                  cancelNotification: true,
                  showsUserInterface: true,
                ),
              ],
              audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
              timeoutAfter: 45000,
            )
          : AndroidNotificationDetails(
              kChatMessageChannelId,
              'Chat messages',
              channelDescription: 'High priority alerts for new messages.',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              sound: const RawResourceAndroidNotificationSound('message'),
              enableVibration: true,
              visibility: NotificationVisibility.public,
              category: AndroidNotificationCategory.message,
              styleInformation: BigTextStyleInformation(body),
              color: const Color(0xFF2563EB),
              ticker: heading,
            );
      final darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
        presentBadge: true,
        interruptionLevel: isCall
            ? InterruptionLevel.timeSensitive
            : InterruptionLevel.active,
        threadIdentifier: isCall ? 'chat_calls' : 'chat_messages',
      );
      final details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );
      await _plugin.show(id, heading, body, details, payload: payload);
      if (isCall) {
        _lastCallNotificationId = id;
      }
    } catch (e) {
      debugPrint('Show notification failed: $e');
      await logPushDebug('show failed: $e');
    }
  }

  static const String appDisplayName = 'AayuDesk';

  /// Builds the WhatsApp-style heading: `AayuDesk - senderName`.
  static String brandedTitle(String title) {
    final t = title.trim();
    if (t.isEmpty) return appDisplayName;
    if (t.toLowerCase().startsWith(appDisplayName.toLowerCase())) return t;
    return '$appDisplayName - $t';
  }

  /// Shows a high priority local alert for a live hub message. Used when the
  /// chat is not open on screen so alerts still work without Firebase.
  static Future<void> showMessageLocal({
    required String conversationId,
    required String messageId,
    required String title,
    required String body,
  }) async {
    final payload = jsonEncode({
      'event': 'messageReceived',
      'conversationId': conversationId,
      'messageId': messageId,
      'conversationTitle': title,
      'preview': body,
    });
    await showLocalNotification(
      id: _stableId('chat_$conversationId'),
      title: title,
      body: body,
      isCall: false,
      payload: payload,
    );
  }

  /// Shows a full-screen high priority alert for an incoming call that arrived
  /// while the app is in the background.
  static Future<void> showIncomingCallLocal({
    required String callId,
    required String callerName,
    required Map<String, dynamic> call,
  }) async {
    final payload = jsonEncode({
      'event': 'incomingCall',
      'conversationId': '',
      'messageId': '',
      'call': call,
      'payload': call,
    });
    await showLocalNotification(
      id: _stableId('call_$callId'),
      title: 'Incoming call',
      body: '$callerName is calling you',
      isCall: true,
      payload: payload,
      callSound: false,
    );
  }

  /// Removes the call alert. The FCM notification Android shows on its own
  /// (while the app is in the background) has an id we cannot know, so all app
  /// notifications are cleared as well.
  static Future<void> cancelCallNotification([String? callId]) async {
    final id = callId != null && callId.isNotEmpty
        ? _stableId('call_$callId')
        : _lastCallNotificationId;
    _lastCallNotificationId = null;
    try {
      if (id != null) await _plugin.cancel(id);
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Removes the chat alert for [conversationId].
  ///
  /// Notifications shown by FCM while the app was in the background are owned
  /// by Android and carry an unknown id, so all app notifications are cleared
  /// too. That keeps the notification center clean as soon as a chat is open.
  static Future<void> cancelMessageNotification(String conversationId) async {
    if (conversationId.isEmpty) return;
    try {
      await _plugin.cancel(_stableId('chat_$conversationId'));
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Removes every notification posted by this app.
  static Future<void> cancelAllNotifications() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  // -------------------------------------------------------------- TAP DATA

  static void _handleLocalResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    _dispatchTapPayload(payload, actionId: response.actionId ?? '');
  }

  static void _dispatchTapPayload(String raw, {String actionId = ''}) {
    final map = _asMap(raw);
    final callMap = _asMap(map['call']);
    final payload = _asMap(map['payload']);
    final tap = ChatNotificationTap(
      event: (map['event'] ?? payload['event'] ?? '').toString(),
      conversationId: (map['conversationId'] ?? payload['conversationId'] ?? '')
          .toString(),
      messageId: (map['messageId'] ?? payload['messageId'] ?? '').toString(),
      call: callMap.isNotEmpty ? callMap : payload,
      raw: map,
      actionId: actionId,
    );
    _deliverTap(tap);
  }

  static void _deliverTap(ChatNotificationTap tap) {
    final callback = onTap;
    if (callback != null) {
      callback(tap);
    } else {
      _pendingTap = tap;
    }
  }

  /// Delivers a tap that happened before the UI was ready.
  static void consumePendingTap() {
    final pending = _pendingTap;
    if (pending == null) return;
    _pendingTap = null;
    final callback = onTap;
    if (callback != null) callback(pending);
  }

  // ----------------------------------------------------------- PARSING

  static _ParsedRemote parseRemoteMessage(RemoteMessage message) {
    final data = Map<String, dynamic>.from(message.data);
    final payload = _asMap(data['payload']);
    var event = (data['event'] ??
            payload['event'] ??
            data['notificationType'] ??
            data['type'] ??
            payload['notificationType'] ??
            payload['type'] ??
            '')
        .toString();
    final conversationId =
        (payload['conversationId'] ?? data['conversationId'] ?? '').toString();
    final messageId = (payload['messageId'] ?? data['messageId'] ?? '')
        .toString();

    Map<String, dynamic> call = {};
    for (final candidate in [
      payload['call'],
      data['call'],
      payload['callDto'],
      data['callDto'],
    ]) {
      final m = _asMap(candidate);
      if (m.isNotEmpty) {
        call = m;
        break;
      }
    }
    if (call.isEmpty &&
        (payload['callerUserId'] != null || payload['calleeUserId'] != null)) {
      call = Map<String, dynamic>.from(payload);
    }
    if (call.isEmpty &&
        (data['callerUserId'] != null || data['calleeUserId'] != null)) {
      call = Map<String, dynamic>.from(data);
    }
    if (event.isEmpty && call.isNotEmpty) {
      event = 'incomingCall';
    }
    final lowerEvent = event.toLowerCase();
    if (call.isNotEmpty &&
        (lowerEvent == 'incomingcall' ||
            lowerEvent == 'callringing' ||
            lowerEvent.contains('incoming'))) {
      event = 'incomingCall';
    } else if (call.isNotEmpty && lowerEvent == 'callupdated') {
      event = 'callUpdated';
    } else if (call.isNotEmpty && isCallEvent(event) && !lowerEvent.contains('update')) {
      event = 'incomingCall';
    }
    return _ParsedRemote(
      event: event,
      conversationId: conversationId,
      messageId: messageId,
      call: call,
      payload: payload.isEmpty ? data : payload,
    );
  }

  static Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        var decoded = jsonDecode(raw);
        if (decoded is String && decoded.trim().isNotEmpty) {
          decoded = jsonDecode(decoded);
        }
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return {};
  }

  static String _callId(Map<String, dynamic> call) {
    for (final key in const ['id', 'callId', 'callID', 'CallId']) {
      final value = call[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  static int _stableId(String key) => key.hashCode & 0x7fffffff;
}

String _truncate(String value, [int max = 1200]) {
  if (value.length <= max) return value;
  return '${value.substring(0, max)}...';
}

class _ParsedRemote {
  final String event;
  final String conversationId;
  final String messageId;
  final Map<String, dynamic> call;
  final Map<String, dynamic> payload;

  const _ParsedRemote({
    required this.event,
    required this.conversationId,
    required this.messageId,
    required this.call,
    required this.payload,
  });
}
