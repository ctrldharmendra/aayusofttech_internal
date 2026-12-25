import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

class ChatServices {
  static Options _authOptions() {
    final accessToken = Get.find<Storagecontroller>().getAccessToken();
    return Options(headers: {'Authorization': 'Bearer $accessToken'});
  }

  static dynamic _data(Response response) {
    final body = response.data;
    if (body is Map) return body['data'];
    return body;
  }

  // ------------------------------------------------------------------ INBOX

  static Future<List<ChatUser>> getUsers() async {
    final res = await Apiconnect.dio.get('/chat/users', options: _authOptions());
    final data = _data(res);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ChatUser.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  static Future<bool> sendPresence() async {
    final res =
        await Apiconnect.dio.post('/chat/presence', options: _authOptions());
    return _data(res) == true;
  }

  static Future<List<InboxConversation>> getConversations() async {
    final res = await Apiconnect.dio.get(
      '/chat/conversations',
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => InboxConversation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  static Future<ChatConversationDetail> getConversation(String id) async {
    final res = await Apiconnect.dio.get(
      '/chat/conversations/$id',
      options: _authOptions(),
    );
    return ChatConversationDetail.fromJson(
      Map<String, dynamic>.from(_data(res) as Map),
    );
  }

  static Future<String> startDirect(String otherUserId) async {
    final res = await Apiconnect.dio.post(
      '/chat/direct',
      data: {'otherUserId': otherUserId},
      options: _authOptions(),
    );
    return _data(res).toString();
  }

  static Future<String> createChannel({
    required String title,
    required List<String> memberUserIds,
  }) async {
    final res = await Apiconnect.dio.post(
      '/chat/channels',
      data: {'title': title, 'memberUserIds': memberUserIds},
      options: _authOptions(),
    );
    return _data(res).toString();
  }

  static Future<int> addMembers(
    String conversationId,
    List<String> userIds,
  ) async {
    final res = await Apiconnect.dio.post(
      '/chat/conversations/$conversationId/members',
      data: {'userIds': userIds},
      options: _authOptions(),
    );
    final data = _data(res);
    return data is num ? data.toInt() : 0;
  }

  static Future<bool> removeMember(String conversationId, String userId) async {
    final res = await Apiconnect.dio.post(
      '/chat/conversations/$conversationId/members/$userId/remove',
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  static Future<bool> deleteConversation(String conversationId) async {
    final res = await Apiconnect.dio.post(
      '/chat/conversations/$conversationId/delete',
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  // --------------------------------------------------------------- MESSAGES

  static Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int take = 50,
    DateTime? before,
  }) async {
    final res = await Apiconnect.dio.get(
      '/chat/conversations/$conversationId/messages',
      queryParameters: {
        'take': take,
        if (before != null) 'before': before.toUtc().toIso8601String(),
      },
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  static Future<String> sendMessage({
    required String conversationId,
    String? body,
    String? replyToMessageId,
    List<String> filePaths = const [],
  }) async {
    final form = FormData();
    final text = body?.trim() ?? '';
    if (text.isNotEmpty) {
      form.fields.add(MapEntry('body', text));
    }
    if (replyToMessageId != null && replyToMessageId.isNotEmpty) {
      form.fields.add(MapEntry('replyToMessageId', replyToMessageId));
    }
    for (final path in filePaths) {
      final name = path.split(RegExp(r'[/\\]')).last;
      form.files.add(
        MapEntry('files', await MultipartFile.fromFile(path, filename: name)),
      );
    }
    final res = await Apiconnect.dio.post(
      '/chat/conversations/$conversationId/messages',
      data: form,
      options: _authOptions(),
    );
    return _data(res).toString();
  }

  static Future<bool> reactToMessage(String messageId, String emoji) async {
    final res = await Apiconnect.dio.post(
      '/chat/messages/$messageId/reactions',
      data: {'emoji': emoji},
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  static Future<ForwardResult> forwardMessage(
    String messageId, {
    List<String> conversationIds = const [],
    List<String> userIds = const [],
  }) async {
    final res = await Apiconnect.dio.post(
      '/chat/messages/$messageId/forward',
      data: {
        'conversationIds': conversationIds,
        'userIds': userIds,
      },
      options: _authOptions(),
    );
    final data = _data(res);
    final map =
        data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    return ForwardResult(
      conversationIds: map['conversationIds'] is List
          ? List<String>.from(
              (map['conversationIds'] as List).map((e) => e.toString()))
          : const [],
      messageIds: map['messageIds'] is List
          ? List<String>.from(
              (map['messageIds'] as List).map((e) => e.toString()))
          : const [],
    );
  }

  static Future<bool> markRead(String conversationId) async {
    final res = await Apiconnect.dio.post(
      '/chat/conversations/$conversationId/read',
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  static Future<bool> editMessage(String messageId, String body) async {
    final res = await Apiconnect.dio.post(
      '/chat/messages/$messageId/edit',
      data: {'body': body},
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  static Future<bool> deleteMessage(String messageId) async {
    final res = await Apiconnect.dio.post(
      '/chat/messages/$messageId/delete',
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  // ------------------------------------------------------------------ FILES

  static Future<List<ChatFile>> getFiles(String conversationId) async {
    final res = await Apiconnect.dio.get(
      '/chat/conversations/$conversationId/files',
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ChatFile.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  static Future<List<int>> downloadFile({
    required String fileId,
    required String conversationId,
  }) async {
    final res = await Apiconnect.dio.get(
      '/chat/files/$fileId/download',
      queryParameters: {'conversationId': conversationId},
      options: Options(
        responseType: ResponseType.bytes,
        headers: {
          'Authorization':
              'Bearer ${Get.find<Storagecontroller>().getAccessToken()}',
        },
      ),
    );
    final data = res.data;
    if (data is List<int>) return data;
    if (data is List) return data.map((e) => e as int).toList();
    return [];
  }

  // ----------------------------------------------------------------- SEARCH

  static Future<List<ChatSearchHit>> search(String query) async {
    final res = await Apiconnect.dio.get(
      '/chat/search',
      queryParameters: {'q': query},
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ChatSearchHit.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  // ---------------------------------------------------------------- RECORDS

  static Future<String> getRecordConversation({
    required String recordType,
    required String recordId,
    String? title,
  }) async {
    final res = await Apiconnect.dio.get(
      '/chat/records/$recordType/$recordId',
      queryParameters: {
        if (title != null && title.isNotEmpty) 'title': title,
      },
      options: _authOptions(),
    );
    return _data(res).toString();
  }

  // ------------------------------------------------------------------ CALLS

  static Future<List<ChatIceServer>> getIceServers() async {
    final res = await Apiconnect.dio.get('/chat/ice', options: _authOptions());
    final data = _data(res);
    List raw = [];
    if (data is List) {
      raw = data;
    } else if (data is Map && data['iceServers'] is List) {
      raw = data['iceServers'] as List;
    }
    final servers = raw
        .whereType<Map>()
        .map((e) => ChatIceServer.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.urls.isNotEmpty)
        .toList();
    if (servers.isEmpty) {
      return const [
        ChatIceServer(urls: ['stun:stun.l.google.com:19302']),
      ];
    }
    return servers;
  }

  static Future<ChatCall> createCall(String calleeUserId) async {
    final res = await Apiconnect.dio.post(
      '/chat/calls',
      data: {'calleeUserId': calleeUserId},
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is Map) {
      return ChatCall.fromJson(Map<String, dynamic>.from(data));
    }
    throw StateError('Invalid call response');
  }

  static Future<ChatCall?> getIncomingCall() async {
    final res = await Apiconnect.dio.get(
      '/chat/calls/incoming',
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is Map) {
      return ChatCall.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  static Future<ChatCall> getCall(String callId) async {
    final res = await Apiconnect.dio.get(
      '/chat/calls/$callId',
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is Map) {
      return ChatCall.fromJson(Map<String, dynamic>.from(data));
    }
    throw StateError('Invalid call response');
  }

  static Future<ChatCall> updateCallStatus(String callId, String status) async {
    final res = await Apiconnect.dio.post(
      '/chat/calls/$callId/status',
      data: {'status': status},
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is Map) {
      return ChatCall.fromJson(Map<String, dynamic>.from(data));
    }
    throw StateError('Invalid call response');
  }

  static Future<bool> postSignal(
    String callId, {
    required String signalType,
    required String payload,
  }) async {
    final res = await Apiconnect.dio.post(
      '/chat/calls/$callId/signals',
      data: {'signalType': signalType, 'payload': payload},
      options: _authOptions(),
    );
    return _data(res) == true;
  }

  static Future<List<ChatSignal>> getSignals(String callId) async {
    final res = await Apiconnect.dio.get(
      '/chat/calls/$callId/signals',
      options: _authOptions(),
    );
    final data = _data(res);
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ChatSignal.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }
}

/// Converts a Dio failure into a user-friendly message per the API problem
/// details shape.
String chatErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final detail = data['detail'] ?? data['title'] ?? data['message'];
      if (detail != null && detail.toString().trim().isNotEmpty) {
        return detail.toString();
      }
    }
    switch (error.response?.statusCode) {
      case 401:
        return 'Your session has expired. Please login again.';
      case 403:
        return 'You do not have permission for this action.';
      case 404:
        return 'This item is no longer available.';
      case 500:
        return 'Something went wrong on the server. Please try again.';
    }
    return error.message ?? 'Something went wrong.';
  }
  return 'Something went wrong.';
}
