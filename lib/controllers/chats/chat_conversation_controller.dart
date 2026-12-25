import 'dart:async';
import 'dart:io';

import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/services/chats/chat_services.dart';
import 'package:aayuemployeetracking/services/notifications/notification_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class ChatConversationController extends GetxController
    implements ActiveChatListener {
  ChatConversationController({
    required this.conversationId,
    required this.initialTitle,
    required this.initialType,
    this.otherUserId,
    this.otherUserName,
    this.recordType,
    this.recordId,
  });

  final String conversationId;
  final String initialTitle;
  final String initialType;
  final String? otherUserId;
  final String? otherUserName;
  final String? recordType;
  final String? recordId;

  static const allowedExtensions = [
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx',
    'png', 'jpg', 'jpeg', 'gif', 'webp', 'txt', 'csv', 'zip',
  ];
  static const blockedExtensions = ['exe', 'bat', 'cmd', 'js', 'msi'];
  static const maxFileBytes = 20 * 1024 * 1024;
  static const reactionEmojis = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingOlder = false.obs;
  final RxBool isSending = false.obs;
  final RxBool hasMore = false.obs;
  final RxString error = ''.obs;
  final Rxn<ChatMessage> replyTarget = Rxn<ChatMessage>();
  final RxList<PendingAttachment> pendingFiles = <PendingAttachment>[].obs;
  final Rxn<ChatConversationDetail> detail = Rxn<ChatConversationDetail>();
  final RxList<ChatFile> sharedFiles = <ChatFile>[].obs;
  final RxBool isLoadingFiles = false.obs;
  final RxBool isDownloading = false.obs;

  ChatControllers get _inbox => Get.find<ChatControllers>();
  Authcontroller get _auth => Get.find<Authcontroller>();

  String get currentUserId =>
      _auth.currentUser.value?.data?.userId?.toString().toLowerCase() ?? '';

  bool get canPost => _inbox.canPost;
  bool get isDirect => initialType.toLowerCase() == 'direct';
  bool get isGroup => initialType.toLowerCase() == 'channel';
  bool get isRecord => initialType.toLowerCase() == 'record';

  String get title {
    final d = detail.value;
    if (d != null && d.title.trim().isNotEmpty && !isDirect) return d.title;
    if (isDirect) {
      if (otherUserName != null && otherUserName!.trim().isNotEmpty) {
        return otherUserName!;
      }
      final d2 = detail.value;
      if (d2 != null) {
        for (final m in d2.members) {
          if (m.userId.toLowerCase() != currentUserId) return m.fullName;
        }
      }
    }
    return initialTitle;
  }

  String? get otherMemberId {
    if (otherUserId != null && otherUserId!.isNotEmpty) return otherUserId;
    final members = detail.value?.members ?? const <ChatMember>[];
    for (final m in members) {
      if (m.userId.toLowerCase() != currentUserId) return m.userId;
    }
    return null;
  }

  String? get otherMemberName {
    if (otherUserName != null && otherUserName!.trim().isNotEmpty) {
      return otherUserName;
    }
    final members = detail.value?.members ?? const <ChatMember>[];
    for (final m in members) {
      if (m.userId.toLowerCase() != currentUserId) return m.fullName;
    }
    return null;
  }

  bool get otherOnline {
    // Use .value so Obx widgets that read this getter subscribe to the lists.
    final users = _inbox.users.value;
    final conversations = _inbox.conversations.value;
    final id = otherMemberId?.toLowerCase();
    if (id == null) return false;
    for (final u in users) {
      if (u.id.toLowerCase() == id) return u.isOnline;
    }
    for (final c in conversations) {
      if (c.id == conversationId || c.otherUserId?.toLowerCase() == id) {
        return c.isOnline;
      }
    }
    return false;
  }

  @override
  void onInit() {
    super.onInit();
    _inbox.openConversationId.value = conversationId;
    _inbox.activeConversation = this;
  }

  @override
  void onClose() {
    if (_inbox.activeConversation == this) {
      _inbox.activeConversation = null;
    }
    if (_inbox.openConversationId.value == conversationId) {
      _inbox.openConversationId.value = '';
    }
    super.onClose();
  }

  Future<void> open() async {
    unawaited(ChatNotificationService.cancelMessageNotification(conversationId));
    await loadMessages(showLoading: true);
    await refreshDetail();
    await _markRead();
    _inbox.refreshInbox();
  }

  Future<void> _markRead() async {
    try {
      await ChatServices.markRead(conversationId);
    } catch (_) {}
  }

  // --------------------------------------------------------------- MESSAGES

  Future<void> loadMessages({bool showLoading = false}) async {
    if (showLoading) isLoading.value = true;
    error.value = '';
    try {
      final list = await ChatServices.getMessages(conversationId, take: 50);
      messages.assignAll(list);
      hasMore.value = list.length == 50;
    } catch (e) {
      error.value = chatErrorMessage(e);
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> reloadMessages() => loadMessages();

  Future<void> loadOlder() async {
    if (isLoadingOlder.value || !hasMore.value || messages.isEmpty) return;
    isLoadingOlder.value = true;
    try {
      final oldest = messages.first.createdAt;
      final list = await ChatServices.getMessages(
        conversationId,
        take: 50,
        before: oldest,
      );
      if (list.isNotEmpty) {
        final existing = messages.map((m) => m.id).toSet();
        final older = list.where((m) => !existing.contains(m.id)).toList();
        messages.insertAll(0, older);
      }
      hasMore.value = list.length == 50;
    } catch (_) {
    } finally {
      isLoadingOlder.value = false;
    }
  }

  Future<bool> sendMessage(String text) async {
    final body = text.trim();
    if (body.isEmpty && pendingFiles.isEmpty) return false;
    if (!canPost) {
      _snack('You do not have permission to send messages.');
      return false;
    }
    isSending.value = true;
    try {
      await ChatServices.sendMessage(
        conversationId: conversationId,
        body: body,
        replyToMessageId: replyTarget.value?.id,
        filePaths: pendingFiles.map((e) => e.path).toList(),
      );
      replyTarget.value = null;
      pendingFiles.clear();
      await reloadMessages();
      _inbox.refreshInbox();
      return true;
    } catch (e) {
      _snack(chatErrorMessage(e));
      return false;
    } finally {
      isSending.value = false;
    }
  }

  Future<void> toggleReaction(String messageId, String emoji) async {
    if (!canPost) {
      _snack('You do not have permission to react.');
      return;
    }
    try {
      await ChatServices.reactToMessage(messageId, emoji);
      await reloadMessages();
    } catch (e) {
      _snack(chatErrorMessage(e));
    }
  }

  Future<void> deleteMessage(String messageId) async {
    try {
      await ChatServices.deleteMessage(messageId);
      await reloadMessages();
      _inbox.refreshInbox();
    } catch (e) {
      _snack(chatErrorMessage(e));
    }
  }

  Future<void> editMessage(String messageId, String newBody) async {
    final body = newBody.trim();
    if (body.isEmpty) return;
    try {
      await ChatServices.editMessage(messageId, body);
      await reloadMessages();
      _inbox.refreshInbox();
    } catch (e) {
      _snack(chatErrorMessage(e));
    }
  }

  Future<bool> forwardMessage(
    String messageId, {
    List<String> conversationIds = const [],
    List<String> userIds = const [],
  }) async {
    if (conversationIds.isEmpty && userIds.isEmpty) {
      _snack('Pick at least one chat or person to forward to.');
      return false;
    }
    try {
      final result = await ChatServices.forwardMessage(
        messageId,
        conversationIds: conversationIds,
        userIds: userIds,
      );
      if (result.conversationIds.contains(conversationId)) {
        await reloadMessages();
      }
      _inbox.refreshInbox();
      return true;
    } catch (e) {
      _snack(chatErrorMessage(e));
      return false;
    }
  }

  void setReply(ChatMessage message) {
    replyTarget.value = message;
  }

  void clearReply() {
    replyTarget.value = null;
  }

  // ------------------------------------------------------------------ FILES

  bool validateFile(String name, int sizeBytes) {
    final ext = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';
    if (blockedExtensions.contains(ext)) {
      _snack('Files of type .$ext are not allowed.');
      return false;
    }
    if (!allowedExtensions.contains(ext)) {
      _snack('This file type is not allowed.');
      return false;
    }
    if (sizeBytes > maxFileBytes) {
      _snack('Each file must be 20 MB or smaller.');
      return false;
    }
    return true;
  }

  Future<void> pickFiles() async {
    if (!canPost) return;
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );
      for (final file in result) {
        final path = file.path;
        if (path == null || path.isEmpty) continue;
        final size = file.lengthSync() ?? await file.length() ?? 0;
        if (!validateFile(file.name, size)) continue;
        pendingFiles.add(
          PendingAttachment(
            path: path,
            name: file.name,
            sizeBytes: size,
          ),
        );
      }
    } catch (e) {
      _snack('Could not pick files.');
    }
  }

  void removePendingFile(int index) {
    if (index >= 0 && index < pendingFiles.length) {
      pendingFiles.removeAt(index);
    }
  }

  Future<void> downloadAttachment(ChatAttachment attachment) async {
    await _downloadAndOpen(attachment.fileId, attachment.fileName);
  }

  Future<void> downloadChatFile(ChatFile file) async {
    await _downloadAndOpen(file.fileId, file.fileName);
  }

  Future<void> _downloadAndOpen(String fileId, String fileName) async {
    if (isDownloading.value) return;
    isDownloading.value = true;
    try {
      final bytes = await ChatServices.downloadFile(
        fileId: fileId,
        conversationId: conversationId,
      );
      if (bytes.isEmpty) {
        _snack('Could not download the file.');
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/chat_files');
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }
      final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final outFile = File('${folder.path}/$safeName');
      await outFile.writeAsBytes(bytes, flush: true);
      await OpenFilex.open(outFile.path);
    } catch (e) {
      _snack(chatErrorMessage(e));
    } finally {
      isDownloading.value = false;
    }
  }

  Future<void> loadSharedFiles() async {
    isLoadingFiles.value = true;
    try {
      sharedFiles.assignAll(await ChatServices.getFiles(conversationId));
    } catch (e) {
      _snack(chatErrorMessage(e));
    } finally {
      isLoadingFiles.value = false;
    }
  }

  // ------------------------------------------------------------- CONVERSATION

  Future<void> refreshDetail() async {
    try {
      detail.value = await ChatServices.getConversation(conversationId);
    } catch (_) {}
  }

  Future<bool> addMembers(List<String> userIds) async {
    try {
      await ChatServices.addMembers(conversationId, userIds);
      await refreshDetail();
      return true;
    } catch (e) {
      _snack(chatErrorMessage(e));
      return false;
    }
  }

  Future<bool> removeMember(String userId) async {
    try {
      await ChatServices.removeMember(conversationId, userId);
      await refreshDetail();
      return true;
    } catch (e) {
      _snack(chatErrorMessage(e));
      return false;
    }
  }

  Future<bool> deleteGroup() async {
    try {
      await ChatServices.deleteConversation(conversationId);
      _inbox.refreshInbox();
      return true;
    } catch (e) {
      _snack(chatErrorMessage(e));
      return false;
    }
  }

  // --------------------------------------------------------- ACTIVE LISTENER

  @override
  void onIncomingMessage() {
    reloadMessages();
  }

  @override
  void onReactionChanged() {
    reloadMessages();
  }

  @override
  void onMembersChanged() {
    refreshDetail();
  }

  @override
  void onConversationRemoved() {
    _snack('This conversation was removed.');
    Get.back<void>();
  }

  void _snack(String message) {
    if (message.trim().isEmpty) return;
    try {
      Get.snackbar('Chat', message);
    } catch (_) {}
  }
}
