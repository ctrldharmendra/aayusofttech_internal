import 'dart:async';
import 'dart:convert';

import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_call_controller.dart';
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/services/chats/chat_services.dart';
import 'package:aayuemployeetracking/services/notifications/notification_service.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:aayuemployeetracking/views/chats/chat_conversation_view.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// Implemented by the open conversation controller so the inbox/hub
/// controller can forward live events without importing the view layer.
abstract class ActiveChatListener {
  void onIncomingMessage();
  void onReactionChanged();
  void onMembersChanged();
  void onConversationRemoved();
}

class ChatControllers extends GetxController with WidgetsBindingObserver {
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxList<InboxConversation> conversations = <InboxConversation>[].obs;
  final RxList<ChatUser> users = <ChatUser>[].obs;
  final RxList<ChatSearchHit> searchResults = <ChatSearchHit>[].obs;
  final RxBool isSearching = false.obs;
  final RxString searchError = ''.obs;
  final RxBool isHubConnected = false.obs;
  final RxString openConversationId = ''.obs;

  ActiveChatListener? activeConversation;

  HubConnection? _hub;
  StreamSubscription? _hubStateSub;
  Timer? _presenceTimer;
  Timer? _inboxPollTimer;
  Timer? _incomingPollTimer;
  Timer? _hubRetryTimer;
  bool _started = false;
  bool _isForeground = true;
  bool _connectingHub = false;
  bool _notificationsRequested = false;

  // ------------------------------------------------------------- PERMISSIONS

  Authcontroller get _auth => Get.find<Authcontroller>();

  String get currentUserId =>
      _auth.currentUser.value?.data?.userId?.toString().toLowerCase() ?? '';

  List<String> get permissions =>
      _auth.currentUser.value?.data?.permissions ?? const [];

  bool hasPermission(String permission) {
    final target = permission.toLowerCase();
    return permissions.any((p) => p.toLowerCase() == target);
  }

  bool get canRead => hasPermission('Communication.Read');
  bool get canPost => hasPermission('Communication.Post');
  bool get canManageChannel => hasPermission('Communication.ManageChannel');

  int get totalUnread =>
      conversations.fold(0, (sum, item) => sum + item.unreadCount);

  bool get isAppForeground => _isForeground;

  /// Groups first, then direct chats and records, newest first inside a group.
  List<InboxConversation> get orderedConversations {
    final list = conversations.toList();
    list.sort((a, b) {
      final aGroup = a.isGroup ? 0 : 1;
      final bGroup = b.isGroup ? 0 : 1;
      if (aGroup != bGroup) return aGroup.compareTo(bGroup);
      final at = a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    stop();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground && _started && canRead) {
      refreshInbox();
      if (!isHubConnected.value) {
        connectHub();
        if (Get.isRegistered<ChatCallController>()) {
          Get.find<ChatCallController>().pollIncoming();
        }
      }
    }
  }

  // ------------------------------------------------------------- LIFECYCLE

  Future<void> start() async {
    if (_started) return;
    if (_auth.currentUser.value == null) {
      await _auth.authMe();
    }
    if (!canRead) return;
    _started = true;

    // Prep notifications and FCM device registration.
    await ChatNotificationService.init();
    ChatNotificationService.onTap = handleNotificationTap;
    ChatNotificationService.shouldSuppress = _shouldSuppressNotification;
    await ChatNotificationService.initFirebase();
    if (!_notificationsRequested) {
      _notificationsRequested = true;
      await ChatNotificationService.requestPermission();
    }
    unawaited(ChatNotificationService.registerTokenIfAvailable());

    _startTimers();
    await refreshAll(showLoading: true);
    unawaited(_sendPresence());
    unawaited(connectHub());
    ChatNotificationService.consumePendingTap();
  }

  Future<void> stop() async {
    _started = false;
    _presenceTimer?.cancel();
    _inboxPollTimer?.cancel();
    _incomingPollTimer?.cancel();
    _hubRetryTimer?.cancel();
    _presenceTimer = null;
    _inboxPollTimer = null;
    _incomingPollTimer = null;
    _hubRetryTimer = null;
    await _hubStateSub?.cancel();
    _hubStateSub = null;
    final hub = _hub;
    _hub = null;
    isHubConnected.value = false;
    try {
      await hub?.stop();
    } catch (_) {}
    if (Get.isRegistered<ChatCallController>()) {
      await Get.find<ChatCallController>().reset();
    }
    ChatNotificationService.onTap = null;
    ChatNotificationService.shouldSuppress = null;
  }

  void _startTimers() {
    _presenceTimer ??= Timer.periodic(const Duration(seconds: 40), (_) {
      if (_isForeground && _started && canRead) {
        unawaited(_sendPresence());
      }
    });
    _inboxPollTimer ??= Timer.periodic(const Duration(seconds: 20), (_) {
      if (!isHubConnected.value && _started && _isForeground && canRead) {
        refreshInbox();
      }
    });
    _incomingPollTimer ??= Timer.periodic(const Duration(seconds: 15), (_) {
      if (!isHubConnected.value &&
          _started &&
          _isForeground &&
          canPost &&
          Get.isRegistered<ChatCallController>()) {
        Get.find<ChatCallController>().pollIncoming();
      }
    });
  }

  Future<void> _sendPresence() async {
    try {
      await ChatServices.sendPresence();
    } catch (_) {}
  }

  // ------------------------------------------------------------ HUB (LIVE)

  Future<void> connectHub() async {
    if (_connectingHub || !canRead) return;
    if (_hub?.state == HubConnectionState.Connected) {
      isHubConnected.value = true;
      return;
    }
    _connectingHub = true;
    try {
      final token = Get.find<Storagecontroller>().getAccessToken() ?? '';
      if (token.isEmpty) return;
      final hub = HubConnectionBuilder()
          .withUrl(
            Apiconnect.chatHubUrl,
            options: HttpConnectionOptions(
              accessTokenFactory: () async =>
                  Get.find<Storagecontroller>().getAccessToken() ?? '',
            ),
          )
          .withAutomaticReconnect()
          .build();
      _hub = hub;
      _registerHubHandlers(hub);
      await _hubStateSub?.cancel();
      _hubStateSub = hub.stateStream.listen((state) {
        isHubConnected.value = state == HubConnectionState.Connected;
        if (state == HubConnectionState.Connected) {
          // Live path is up: fallback polling stops itself. Refresh once.
          refreshInbox();
          if (Get.isRegistered<ChatCallController>()) {
            Get.find<ChatCallController>().pollIncoming();
          }
        }
      });
      hub.onreconnecting(({Exception? error}) {
        debugPrint('Chat hub reconnecting: $error');
        isHubConnected.value = false;
      });
      hub.onreconnected(({String? connectionId}) {
        isHubConnected.value = true;
        refreshInbox();
        if (Get.isRegistered<ChatCallController>()) {
          Get.find<ChatCallController>().pollIncoming();
        }
      });
      hub.onclose(({Exception? error}) {
        debugPrint('Chat hub closed: $error');
        isHubConnected.value = false;
        _scheduleHubRetry();
      });
      try {
        await hub.start();
        debugPrint('Chat hub connected: ${Apiconnect.chatHubUrl}');
        isHubConnected.value = true;
      } catch (e, st) {
        debugPrint('Chat hub start failed: $e');
        debugPrint('Chat hub stack: $st');
        isHubConnected.value = false;
        _scheduleHubRetry();
      }
    } finally {
      _connectingHub = false;
    }
  }

  void _scheduleHubRetry() {
    if (!_started || !canRead || isHubConnected.value) return;
    _hubRetryTimer?.cancel();
    _hubRetryTimer = Timer(const Duration(seconds: 5), () {
      if (_started && !isHubConnected.value) {
        connectHub();
      }
    });
  }

  /// Reconnects the hub with the refreshed access token.
  Future<void> reconnectHub() async {
    final hub = _hub;
    _hub = null;
    try {
      await hub?.stop();
    } catch (_) {}
    isHubConnected.value = false;
    await connectHub();
  }

  void _registerHubHandlers(HubConnection hub) {
    hub.on('messageReceived', (args) => _handleMessageReceived(_event(args)));
    hub.on('inboxUpdated', (_) => refreshInbox());
    hub.on('conversationRead', (_) => refreshInbox());
    hub.on('reactionChanged', (args) => _handleReactionChanged(_event(args)));
    hub.on('membersChanged', (args) => _handleMembersChanged(_event(args)));
    hub.on('conversationRemoved', (args) {
      final event = _event(args);
      final id = event?['conversationId']?.toString();
      if (id != null && id == openConversationId.value) {
        activeConversation?.onConversationRemoved();
      }
      refreshInbox();
    });
    hub.on('incomingCall', (args) {
      final event = _event(args);
      if (event == null || !Get.isRegistered<ChatCallController>()) return;
      Get.find<ChatCallController>()
          .handleIncomingCall(ChatCall.fromJson(event));
    });
    hub.on('callUpdated', (args) {
      final event = _event(args);
      if (event == null || !Get.isRegistered<ChatCallController>()) return;
      Get.find<ChatCallController>().handleCallUpdated(
        ChatCall.fromJson(event),
      );
    });
    hub.on('callSignal', (args) {
      final event = _event(args);
      if (event == null || !Get.isRegistered<ChatCallController>()) return;
      final callId = event['callId']?.toString() ?? '';
      final signalType = event['signalType']?.toString() ?? '';
      Get.find<ChatCallController>().handleSignalEvent(callId, signalType);
    });
  }

  Map<String, dynamic>? _event(List<Object?>? args) {
    if (args == null || args.isEmpty) return null;
    final raw = args.first;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return null;
  }

  void _handleMessageReceived(Map<String, dynamic>? event) {
    final convId = event?['conversationId']?.toString() ?? '';
    final messageId = event?['messageId']?.toString() ?? '';
    final preview = event?['preview']?.toString() ?? '';
    final isOpen = convId.isNotEmpty &&
        convId == openConversationId.value &&
        activeConversation != null;
    if (isOpen) {
      activeConversation!.onIncomingMessage();
    }
    unawaited(_refreshInboxAndNotify(convId, messageId, preview, isOpen));
  }

  Future<void> _refreshInboxAndNotify(
    String convId,
    String messageId,
    String preview,
    bool isOpen,
  ) async {
    await refreshInbox();
    if (convId.isEmpty || !_started) return;
    if (isOpen && _isForeground) return; // already visible on screen
    final conv = conversationById(convId);
    if (conv == null) return;
    final mine =
        (conv.lastAuthorUserId ?? '').toLowerCase() == currentUserId;
    if (mine) return; // do not alert for your own sent message
    final body = preview.trim().isNotEmpty
        ? preview.trim()
        : ((conv.lastBody ?? '').trim().isNotEmpty
            ? conv.lastBody!.trim()
            : 'You have a new message');
    await ChatNotificationService.showMessageLocal(
      conversationId: convId,
      messageId: messageId,
      title: conv.isDirect ? conv.title : '${conv.title}',
      body: conv.isGroup &&
              (conv.lastAuthorName ?? '').trim().isNotEmpty &&
              !preview.contains(conv.lastAuthorName!)
          ? '${conv.lastAuthorName}: $body'
          : body,
    );
  }

  void _handleReactionChanged(Map<String, dynamic>? event) {
    final convId = event?['conversationId']?.toString() ?? '';
    if (convId.isNotEmpty &&
        convId == openConversationId.value &&
        activeConversation != null) {
      activeConversation!.onReactionChanged();
    }
  }

  void _handleMembersChanged(Map<String, dynamic>? event) {
    final convId = event?['conversationId']?.toString() ?? '';
    if (convId.isNotEmpty &&
        convId == openConversationId.value &&
        activeConversation != null) {
      activeConversation!.onMembersChanged();
    }
    refreshInbox();
  }

  // ------------------------------------------------------- PUSH / TAPS

  bool _shouldSuppressNotification(String event, String conversationId) {
    final isCall = event == 'incomingCall' || event == 'callUpdated';
    if (isCall) {
      if (Get.isRegistered<ChatCallController>()) {
        final callController = Get.find<ChatCallController>();
        return callController.incomingCall.value != null ||
            callController.activeCall.value != null;
      }
      return false;
    }
    return conversationId.isNotEmpty &&
        conversationId == openConversationId.value;
  }

  Future<void> handleNotificationTap(ChatNotificationTap tap) async {
    final action = tap.actionId.toLowerCase();
    if (tap.call.isNotEmpty || action.isNotEmpty) {
      final call = ChatCall.fromJson(tap.call);
      if (Get.isRegistered<ChatCallController>()) {
        final callController = Get.find<ChatCallController>();
        final isMine = call.calleeUserId.isEmpty ||
            call.calleeUserId.toLowerCase() == currentUserId;
        if (call.id.isNotEmpty &&
            call.isRinging &&
            isMine) {
          if (action == 'accept') {
            // Answering starts the call at once; do not start the ringtone.
            callController.handleIncomingCall(call, ring: false);
            await callController.acceptIncoming();
            return;
          }
          callController.handleIncomingCall(call);
          if (action == 'decline') {
            await callController.rejectIncoming();
            return;
          }
          unawaited(_verifyIncomingCall(call.id));
          return;
        }
        if (action == 'decline') {
          // The call may already be loaded in the controller.
          final pending = callController.incomingCall.value;
          if (pending != null &&
              (call.id.isEmpty || pending.id == call.id)) {
            await callController.rejectIncoming();
          }
          return;
        }
        unawaited(callController.pollIncoming());
        return;
      }
    }
    var convId = tap.conversationId;
    if (convId.isEmpty) {
      convId = _conversationIdFromLink(tap.raw['linkUrl']?.toString());
    }
    if (convId.isEmpty) return;
    try {
      await refreshInbox();
    } catch (_) {}
    final conv = conversationById(convId);
    final title = conv?.title ??
        tap.raw['conversationTitle']?.toString() ??
        tap.payloadTitle() ??
        'Chat';
    final type = conv?.type ?? 'Direct';
    final otherUserId = conv?.otherUserId;
    final otherUserName = conv?.isDirect == true ? conv?.title : null;
    Get.to(
      () => ChatConversationView(
        conversationId: convId,
        title: title,
        type: type,
        otherUserId: otherUserId,
        otherUserName: otherUserName,
      ),
    );
  }

  Future<void> _verifyIncomingCall(String callId) async {
    try {
      final latest = await ChatServices.getCall(callId);
      if (latest.isFinal && Get.isRegistered<ChatCallController>()) {
        Get.find<ChatCallController>().handleCallUpdated(latest);
      }
    } catch (_) {}
  }

  String _conversationIdFromLink(String? linkUrl) {
    if (linkUrl == null || linkUrl.isEmpty) return '';
    try {
      final uri = Uri.parse(linkUrl);
      final id = uri.queryParameters['id'] ?? uri.queryParameters['conversationId'];
      return id ?? '';
    } catch (_) {
      return '';
    }
  }

  InboxConversation? conversationById(String id) {
    for (final c in conversations) {
      if (c.id == id) return c;
    }
    return null;
  }

  // --------------------------------------------------------------- DATA

  Future<void> refreshAll({bool showLoading = false}) async {
    if (!canRead) return;
    if (showLoading) isLoading.value = true;
    error.value = '';
    try {
      final results = await Future.wait([
        ChatServices.getUsers(),
        ChatServices.getConversations(),
      ]);
      users.assignAll(results[0] as List<ChatUser>);
      conversations.assignAll(results[1] as List<InboxConversation>);
    } catch (e) {
      if (showLoading) error.value = chatErrorMessage(e);
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> refreshInbox({bool showLoading = false}) async {
    if (!canRead) return;
    if (showLoading) isLoading.value = true;
    try {
      final list = await ChatServices.getConversations();
      conversations.assignAll(list);
      error.value = '';
    } catch (e) {
      if (showLoading) error.value = chatErrorMessage(e);
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> refreshUsers() async {
    if (!canRead) return;
    try {
      users.assignAll(await ChatServices.getUsers());
    } catch (_) {}
  }

  Future<void> searchChats(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      searchResults.clear();
      searchError.value = '';
      return;
    }
    isSearching.value = true;
    searchError.value = '';
    try {
      searchResults.assignAll(await ChatServices.search(q));
    } catch (e) {
      searchError.value = chatErrorMessage(e);
      searchResults.clear();
    } finally {
      isSearching.value = false;
    }
  }

  void clearSearch() {
    searchResults.clear();
    searchError.value = '';
  }

  // ---------------------------------------------------------- CONVERSATIONS

  Future<String?> openDirectConversation(String otherUserId) async {
    try {
      return await ChatServices.startDirect(otherUserId);
    } catch (e) {
      Get.snackbar('Chat', chatErrorMessage(e));
      return null;
    }
  }

  Future<String?> openRecordConversation({
    required String recordType,
    required String recordId,
    String? title,
  }) async {
    try {
      return await ChatServices.getRecordConversation(
        recordType: recordType,
        recordId: recordId,
        title: title,
      );
    } catch (e) {
      Get.snackbar('Discussion', chatErrorMessage(e));
      return null;
    }
  }

  Future<String?> createGroup({
    required String title,
    required List<String> memberIds,
  }) async {
    try {
      final id = await ChatServices.createChannel(
        title: title,
        memberUserIds: memberIds,
      );
      await refreshInbox();
      return id;
    } catch (e) {
      Get.snackbar('Create group', chatErrorMessage(e));
      return null;
    }
  }

  String userNameById(String userId) {
    final id = userId.toLowerCase();
    for (final u in users) {
      if (u.id.toLowerCase() == id) return u.fullName;
    }
    return 'Colleague';
  }
}

extension on ChatNotificationTap {
  String? payloadTitle() {
    final payload = raw['payload'];
    if (payload is Map) {
      final title = payload['conversationTitle'] ?? payload['authorName'];
      if (title != null && title.toString().trim().isNotEmpty) {
        return title.toString();
      }
    }
    return null;
  }
}
