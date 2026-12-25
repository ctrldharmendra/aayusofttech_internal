/// Parses a chat timestamp as UTC. Chat API values are UTC and may arrive
/// without a trailing `Z` (for example `2026-12-24T08:03:48.2543701`).
DateTime? parseChatUtc(dynamic raw) {
  if (raw == null) return null;
  var s = raw.toString().trim();
  if (s.isEmpty) return null;
  if (!RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(s)) {
    s = '${s}Z';
  }
  return DateTime.tryParse(s)?.toUtc();
}

String _str(dynamic v, [String fallback = '']) =>
    v == null ? fallback : v.toString();

int _int(dynamic v, [int fallback = 0]) {
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

bool _bool(dynamic v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return v.toLowerCase() == 'true';
  return fallback;
}

class ChatUser {
  final String id;
  final String fullName;
  final String? email;
  final bool isActive;
  final bool isOnline;
  final DateTime? lastSeenAt;
  final String? role;

  const ChatUser({
    required this.id,
    required this.fullName,
    this.email,
    this.isActive = true,
    this.isOnline = false,
    this.lastSeenAt,
    this.role,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) => ChatUser(
        id: _str(json['id'] ?? json['userId']),
        fullName: _str(json['fullName'] ?? json['name'], 'Unknown'),
        email: json['email']?.toString(),
        isActive: _bool(json['isActive'], true),
        isOnline: _bool(json['isOnline']),
        lastSeenAt: parseChatUtc(json['lastSeenAt']),
        role: json['role']?.toString(),
      );
}

class InboxConversation {
  final String id;
  final String type; // Direct | Channel | Record
  final String title;
  final String? recordType;
  final String? recordId;
  final String? lastBody;
  final DateTime? lastMessageAt;
  final String? lastAuthorName;
  final String? otherUserId;
  final int unreadCount;
  final String? lastAuthorUserId;
  final String? lastReceiptStatus;
  final bool isOnline;

  const InboxConversation({
    required this.id,
    required this.type,
    required this.title,
    this.recordType,
    this.recordId,
    this.lastBody,
    this.lastMessageAt,
    this.lastAuthorName,
    this.otherUserId,
    this.unreadCount = 0,
    this.lastAuthorUserId,
    this.lastReceiptStatus,
    this.isOnline = false,
  });

  bool get isDirect => type.toLowerCase() == 'direct';
  bool get isGroup => type.toLowerCase() == 'channel';
  bool get isRecord => type.toLowerCase() == 'record';

  /// UI label: Channel is shown as Group.
  String get displayType {
    if (isGroup) return 'Group';
    if (isRecord) return recordType ?? 'Record';
    return 'Direct';
  }

  factory InboxConversation.fromJson(Map<String, dynamic> json) =>
      InboxConversation(
        id: _str(json['id']),
        type: _str(json['type'], 'Direct'),
        title: _str(json['title'], 'Unknown'),
        recordType: json['recordType']?.toString(),
        recordId: json['recordId']?.toString(),
        lastBody: json['lastBody']?.toString(),
        lastMessageAt: parseChatUtc(json['lastMessageAt']),
        lastAuthorName: json['lastAuthorName']?.toString(),
        otherUserId: json['otherUserId']?.toString(),
        unreadCount: _int(json['unreadCount']),
        lastAuthorUserId: json['lastAuthorUserId']?.toString(),
        lastReceiptStatus: json['lastReceiptStatus']?.toString(),
        isOnline: _bool(json['isOnline']),
      );
}

class ChatAttachment {
  final String fileId;
  final String fileName;
  final String? contentType;
  final int fileSizeBytes;

  const ChatAttachment({
    required this.fileId,
    required this.fileName,
    this.contentType,
    this.fileSizeBytes = 0,
  });

  factory ChatAttachment.fromJson(Map<String, dynamic> json) => ChatAttachment(
        fileId: _str(json['fileId'] ?? json['id']),
        fileName: _str(json['fileName'] ?? json['name'], 'file'),
        contentType: json['contentType']?.toString(),
        fileSizeBytes: _int(json['fileSizeBytes'] ?? json['size']),
      );
}

class ChatFile {
  final String fileId;
  final String fileName;
  final String? contentType;
  final int fileSizeBytes;
  final DateTime? createdAt;
  final String? authorName;

  const ChatFile({
    required this.fileId,
    required this.fileName,
    this.contentType,
    this.fileSizeBytes = 0,
    this.createdAt,
    this.authorName,
  });

  factory ChatFile.fromJson(Map<String, dynamic> json) => ChatFile(
        fileId: _str(json['fileId'] ?? json['id']),
        fileName: _str(json['fileName'] ?? json['name'], 'file'),
        contentType: json['contentType']?.toString(),
        fileSizeBytes: _int(json['fileSizeBytes'] ?? json['size']),
        createdAt: parseChatUtc(json['createdAt']),
        authorName: json['authorName']?.toString(),
      );
}

class ChatReaction {
  final String emoji;
  final int count;
  final bool mine;
  final List<String> names;

  const ChatReaction({
    required this.emoji,
    required this.count,
    required this.mine,
    required this.names,
  });

  factory ChatReaction.fromJson(Map<String, dynamic> json) => ChatReaction(
        emoji: _str(json['emoji']),
        count: _int(json['count']),
        mine: _bool(json['mine']),
        names: json['names'] is List
            ? List<String>.from((json['names'] as List).map((e) => e.toString()))
            : const [],
      );
}

class ChatMessage {
  final String id;
  final String conversationId;
  final String authorUserId;
  final String authorName;
  final String? body;
  final String? replyToMessageId;
  final DateTime? editedAt;
  final DateTime? deletedAt;
  final DateTime? createdAt;
  final List<ChatAttachment> attachments;
  final String? receiptStatus;
  final String? replyToAuthorName;
  final String? replyToBody;
  final bool replyToDeleted;
  final bool replyToHasAttachments;
  final bool isForwarded;
  final List<ChatReaction> reactions;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.authorUserId,
    required this.authorName,
    this.body,
    this.replyToMessageId,
    this.editedAt,
    this.deletedAt,
    this.createdAt,
    this.attachments = const [],
    this.receiptStatus,
    this.replyToAuthorName,
    this.replyToBody,
    this.replyToDeleted = false,
    this.replyToHasAttachments = false,
    this.isForwarded = false,
    this.reactions = const [],
  });

  bool get isDeleted => deletedAt != null;

  String get displayBody {
    if (isDeleted) return 'This message was deleted';
    return body ?? '';
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: _str(json['id']),
        conversationId: _str(json['conversationId']),
        authorUserId: _str(json['authorUserId']),
        authorName: _str(json['authorName'], 'Unknown'),
        body: json['body']?.toString(),
        replyToMessageId: json['replyToMessageId']?.toString(),
        editedAt: parseChatUtc(json['editedAt']),
        deletedAt: parseChatUtc(json['deletedAt']),
        createdAt: parseChatUtc(json['createdAt']),
        attachments: json['attachments'] is List
            ? (json['attachments'] as List)
                .whereType<Map>()
                .map((e) => ChatAttachment.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : const [],
        receiptStatus: json['receiptStatus']?.toString(),
        replyToAuthorName: json['replyToAuthorName']?.toString(),
        replyToBody: json['replyToBody']?.toString(),
        replyToDeleted: _bool(json['replyToDeleted']),
        replyToHasAttachments: _bool(json['replyToHasAttachments']),
        isForwarded: _bool(json['isForwarded']),
        reactions: json['reactions'] is List
            ? (json['reactions'] as List)
                .whereType<Map>()
                .map((e) => ChatReaction.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : const [],
      );
}

class ChatMember {
  final String userId;
  final String fullName;
  final String? email;
  final String role;
  final bool isOnline;

  const ChatMember({
    required this.userId,
    required this.fullName,
    this.email,
    this.role = 'Member',
    this.isOnline = false,
  });

  bool get isOwner => role.toLowerCase() == 'owner';

  factory ChatMember.fromJson(Map<String, dynamic> json) => ChatMember(
        userId: _str(json['userId'] ?? json['id']),
        fullName: _str(json['fullName'] ?? json['name'], 'Unknown'),
        email: json['email']?.toString(),
        role: _str(json['role'], 'Member'),
        isOnline: _bool(json['isOnline']),
      );
}

class ChatConversationDetail {
  final String id;
  final String type;
  final String title;
  final String? recordType;
  final String? recordId;
  final List<ChatMember> members;

  const ChatConversationDetail({
    required this.id,
    required this.type,
    required this.title,
    this.recordType,
    this.recordId,
    this.members = const [],
  });

  factory ChatConversationDetail.fromJson(Map<String, dynamic> json) =>
      ChatConversationDetail(
        id: _str(json['id']),
        type: _str(json['type'], 'Direct'),
        title: _str(json['title'], 'Conversation'),
        recordType: json['recordType']?.toString(),
        recordId: json['recordId']?.toString(),
        members: json['members'] is List
            ? (json['members'] as List)
                .whereType<Map>()
                .map((e) => ChatMember.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : const [],
      );
}

class ChatCall {
  final String id;
  final String callerUserId;
  final String calleeUserId;
  final String callerName;
  final String calleeName;
  final String status; // Ringing | Active | Rejected | Ended | Missed
  final DateTime? startedAt;
  final DateTime? answeredAt;
  final DateTime? endedAt;

  const ChatCall({
    required this.id,
    required this.callerUserId,
    required this.calleeUserId,
    required this.callerName,
    required this.calleeName,
    required this.status,
    this.startedAt,
    this.answeredAt,
    this.endedAt,
  });

  bool get isRinging => status.toLowerCase() == 'ringing';
  bool get isActive => status.toLowerCase() == 'active';
  bool get isFinal {
    final s = status.toLowerCase();
    return s == 'rejected' || s == 'ended' || s == 'missed';
  }

  ChatCall copyWith({String? status, DateTime? answeredAt, DateTime? endedAt}) =>
      ChatCall(
        id: id,
        callerUserId: callerUserId,
        calleeUserId: calleeUserId,
        callerName: callerName,
        calleeName: calleeName,
        status: status ?? this.status,
        startedAt: startedAt,
        answeredAt: answeredAt ?? this.answeredAt,
        endedAt: endedAt ?? this.endedAt,
      );

  factory ChatCall.fromJson(Map<String, dynamic> json) => ChatCall(
        id: _str(json['id']),
        callerUserId: _str(json['callerUserId']),
        calleeUserId: _str(json['calleeUserId']),
        callerName: _str(json['callerName'], 'Unknown'),
        calleeName: _str(json['calleeName'], 'Unknown'),
        status: _str(json['status'], 'Ringing'),
        startedAt: parseChatUtc(json['startedAt']),
        answeredAt: parseChatUtc(json['answeredAt']),
        endedAt: parseChatUtc(json['endedAt']),
      );
}

class ChatSignal {
  final String id;
  final String callId;
  final String fromUserId;
  final String signalType;
  final String payload;
  final DateTime? createdAt;

  const ChatSignal({
    required this.id,
    required this.callId,
    required this.fromUserId,
    required this.signalType,
    required this.payload,
    this.createdAt,
  });

  factory ChatSignal.fromJson(Map<String, dynamic> json) => ChatSignal(
        id: _str(json['id']),
        callId: _str(json['callId']),
        fromUserId: _str(json['fromUserId']),
        signalType: _str(json['signalType']),
        payload: _str(json['payload']),
        createdAt: parseChatUtc(json['createdAt']),
      );
}

class ChatIceServer {
  final List<String> urls;
  final String? username;
  final String? credential;

  const ChatIceServer({required this.urls, this.username, this.credential});

  factory ChatIceServer.fromJson(Map<String, dynamic> json) {
    final rawUrls = json['urls'] ?? json['url'];
    final urls = <String>[];
    if (rawUrls is List) {
      urls.addAll(rawUrls.map((e) => e.toString()));
    } else if (rawUrls != null) {
      urls.add(rawUrls.toString());
    }
    return ChatIceServer(
      urls: urls,
      username: json['username']?.toString(),
      credential: json['credential']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'urls': urls,
        if (username != null && username!.isNotEmpty) 'username': username,
        if (credential != null && credential!.isNotEmpty)
          'credential': credential,
      };
}

class ChatSearchHit {
  final String conversationId;
  final String conversationTitle;
  final String messageId;
  final String authorName;
  final String? body;
  final DateTime? createdAt;

  const ChatSearchHit({
    required this.conversationId,
    required this.conversationTitle,
    required this.messageId,
    required this.authorName,
    this.body,
    this.createdAt,
  });

  factory ChatSearchHit.fromJson(Map<String, dynamic> json) {
    final message = json['message'] is Map
        ? Map<String, dynamic>.from(json['message'] as Map)
        : null;
    return ChatSearchHit(
      conversationId:
          _str(json['conversationId'] ?? json['id'] ?? message?['conversationId']),
      conversationTitle: _str(
        json['conversationTitle'] ??
            json['title'] ??
            json['conversationName'] ??
            'Conversation',
      ),
      messageId: _str(json['messageId'] ?? message?['id']),
      authorName: _str(json['authorName'] ?? message?['authorName'], 'Unknown'),
      body: (json['body'] ?? message?['body'])?.toString(),
      createdAt: parseChatUtc(json['createdAt'] ?? message?['createdAt']),
    );
  }
}

class PendingAttachment {
  final String path;
  final String name;
  final int sizeBytes;

  const PendingAttachment({
    required this.path,
    required this.name,
    required this.sizeBytes,
  });
}

class ForwardResult {
  final List<String> conversationIds;
  final List<String> messageIds;

  const ForwardResult({
    required this.conversationIds,
    required this.messageIds,
  });
}
