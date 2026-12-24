import 'package:aayuemployeetracking/services/chats/chat_services.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class ChatUserItem {
  final String userId;
  final String? conversationId;
  final String fullName;
  final String? email;
  final bool isOnline;
  final String? lastBody;
  final DateTime? lastMessageAt;
  final int unreadCount;

  const ChatUserItem({
    required this.userId,
    this.conversationId,
    required this.fullName,
    this.email,
    required this.isOnline,
    this.lastBody,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  String get subtitle {
    if (lastBody != null && lastBody!.trim().isNotEmpty) {
      return lastBody!.trim();
    }
    return isOnline ? 'Available' : 'Tap to chat';
  }
}

class ChatControllers extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxList<ChatUserItem> chatList = <ChatUserItem>[].obs;

  Future<void> getChats() async {
    try {
      isLoading.value = true;
      error.value = '';

      final responses = await Future.wait([
        ChatServices.getUsers(),
        ChatServices.getConversations(),
      ]);

      final usersRes = responses[0].data;
      final convRes = responses[1].data;

      final List users = usersRes['success'] == true && usersRes['data'] is List
          ? usersRes['data']
          : [];
      final List conversations =
          convRes['success'] == true && convRes['data'] is List
              ? convRes['data']
              : [];

      final Map<String, Map<String, dynamic>> convByUserId = {};
      for (final conv in conversations) {
        final otherId = conv['otherUserId']?.toString();
        if (otherId != null && otherId.isNotEmpty) {
          convByUserId[otherId] = Map<String, dynamic>.from(conv);
        }
      }

      final items = <ChatUserItem>[];
      final seenUserIds = <String>{};

      for (final rawUser in users) {
        final user = Map<String, dynamic>.from(rawUser);
        final userId = user['id'].toString();
        seenUserIds.add(userId);
        final conv = convByUserId[userId];

        items.add(
          ChatUserItem(
            userId: userId,
            conversationId: conv?['id']?.toString(),
            fullName:
                (user['fullName'] ?? conv?['title'] ?? 'Unknown').toString(),
            email: user['email']?.toString(),
            isOnline: (conv?['isOnline'] ?? user['isOnline'] ?? false) == true,
            lastBody: conv?['lastBody']?.toString(),
            lastMessageAt: conv?['lastMessageAt'] != null
                ? DateTime.tryParse(conv!['lastMessageAt'].toString())
                : null,
            unreadCount: (conv?['unreadCount'] as num?)?.toInt() ?? 0,
          ),
        );
      }

      // Fallback if a conversation's otherUserId is missing from /chat/users
      for (final rawConv in conversations) {
        final conv = Map<String, dynamic>.from(rawConv);
        final otherId = conv['otherUserId']?.toString();
        if (otherId == null ||
            otherId.isEmpty ||
            seenUserIds.contains(otherId)) {
          continue;
        }
        items.add(
          ChatUserItem(
            userId: otherId,
            conversationId: conv['id']?.toString(),
            fullName: (conv['title'] ?? 'Unknown').toString(),
            isOnline: conv['isOnline'] == true,
            lastBody: conv['lastBody']?.toString(),
            lastMessageAt: conv['lastMessageAt'] != null
                ? DateTime.tryParse(conv['lastMessageAt'].toString())
                : null,
            unreadCount: (conv['unreadCount'] as num?)?.toInt() ?? 0,
          ),
        );
      }

      items.sort((a, b) {
        if (a.lastMessageAt != null && b.lastMessageAt != null) {
          return b.lastMessageAt!.compareTo(a.lastMessageAt!);
        }
        if (a.lastMessageAt != null) return -1;
        if (b.lastMessageAt != null) return 1;
        return a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());
      });

      chatList.assignAll(items);
    } on DioException catch (e) {
      error.value = e.message ?? 'Something went wrong.';
    } finally {
      isLoading.value = false;
    }
  }
}