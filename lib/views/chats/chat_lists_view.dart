import 'dart:async';

import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/views/chats/chat_conversation_view.dart';
import 'package:aayuemployeetracking/views/chats/new_chat_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatListView extends StatefulWidget {
  const ChatListView({super.key});

  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  final ChatControllers controller = Get.find<ChatControllers>();
  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;
  String _query = '';

  static const _avatarColors = [
    Color(0xFFE54863),
    Color(0xFF2563EB),
    Color(0xFF475569),
    Color(0xFF0D9488),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.start();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
    if (value.trim().isEmpty) {
      controller.clearSearch();
    }
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    setState(() => _query = '');
    controller.clearSearch();
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) {
      final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final mm = local.minute.toString().padLeft(2, '0');
      final period = local.hour >= 12 ? 'PM' : 'AM';
      return '${hour12.toString().padLeft(2, '0')}:$mm $period';
    }
    if (diff == 1) return 'Yesterday';
    if (diff < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[local.weekday - 1];
    }
    return '${local.day}/${local.month}/${local.year % 100}';
  }

  Future<void> _openConversationById({
    required String id,
    required String title,
    required String type,
    String? otherUserId,
    String? otherUserName,
    String? recordType,
    String? recordId,
  }) async {
    await Get.to(
      () => ChatConversationView(
        conversationId: id,
        title: title,
        type: type,
        otherUserId: otherUserId,
        otherUserName: otherUserName,
        recordType: recordType,
        recordId: recordId,
      ),
    );
    controller.refreshInbox();
  }

  Future<void> _openConversation(InboxConversation conv) async {
    await _openConversationById(
      id: conv.id,
      title: conv.title,
      type: conv.type,
      otherUserId: conv.otherUserId,
      otherUserName: conv.isDirect ? conv.title : null,
      recordType: conv.recordType,
      recordId: conv.recordId,
    );
  }

  Future<void> _openPerson(ChatUser user) async {
    final id = await controller.openDirectConversation(user.id);
    if (id == null || id.isEmpty) return;
    await _openConversationById(
      id: id,
      title: user.fullName,
      type: 'Direct',
      otherUserId: user.id,
      otherUserName: user.fullName,
    );
  }

  void _openNewChat() {
    Get.to(() => const NewChatView(groupOnly: true));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      color: c.background,
      child: Stack(
        children: [
          Obx(() {
        if (!controller.canRead) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'You do not have permission to open chat.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return Column(
          children: [
            _buildSearchHeader(),
            Obx(() {
              if (!controller.isHubConnected.value) {
                return Container(
                  width: double.infinity,
                  color: c.warningBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 1.8),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Reconnecting live updates…',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: c.warningText,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
            Expanded(
              child: _buildHomeList(),
            ),
          ],
        );
      }),
          if (controller.canPost)
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                heroTag: 'chat_fab',
                onPressed: _openNewChat,
                backgroundColor: c.primaryStrong,
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search people and groups',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: _clearSearch,
                      )
                    : null,
                filled: true,
                fillColor: c.surfaceAlt,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildHomeList() {
    final c = context.colors;
    final q = _query.trim().toLowerCase();
    var conversations = controller.orderedConversations
        .where((c) => c.isDirect || c.isGroup)
        .toList();
    if (q.isNotEmpty) {
      conversations = conversations
          .where((c) =>
              c.title.toLowerCase().contains(q) ||
              (c.lastBody ?? '').toLowerCase().contains(q) ||
              c.displayType.toLowerCase().contains(q))
          .toList();
    }
    final directConversations =
        conversations.where((c) => c.isDirect).toList();
    final groupConversations = conversations.where((c) => c.isGroup).toList();
    final currentId = controller.currentUserId;
    final existingDirectIds = <String>{};
    for (final c in conversations) {
      final id = c.otherUserId?.toLowerCase();
      if (id != null) existingDirectIds.add(id);
    }
    var people = controller.users
        .where((u) => u.id.toLowerCase() != currentId)
        .toList()
      ..sort((a, b) {
        if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
        return a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());
      });
    if (q.isNotEmpty) {
      people = people
          .where((u) =>
              u.fullName.toLowerCase().contains(q) ||
              (u.email ?? '').toLowerCase().contains(q) ||
              (u.role ?? '').toLowerCase().contains(q))
          .toList();
    }
    final newPeople =
        people.where((u) => !existingDirectIds.contains(u.id.toLowerCase())).toList();
    final peopleToShow = q.isNotEmpty
        ? people
        : (newPeople.isEmpty && directConversations.isEmpty
            ? people
            : newPeople);

    return RefreshIndicator(
      onRefresh: () async {
        await controller.refreshAll();
        await controller.refreshUsers();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (controller.isLoading.value &&
              conversations.isEmpty &&
              people.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (controller.error.value.isNotEmpty && conversations.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      controller.error.value,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () =>
                          controller.refreshAll(showLoading: true),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            if (directConversations.isNotEmpty || peopleToShow.isNotEmpty) ...[
              _sectionHeader('PEOPLE', c),
              for (final conv in directConversations)
                _buildConversationTile(conv, c),
              for (final user in peopleToShow)
                _buildPersonTile(user, c),
            ],
            if (groupConversations.isNotEmpty) ...[
              _sectionHeader('GROUP', c),
              for (final conv in groupConversations)
                _buildConversationTile(conv, c),
            ],
            if (!controller.isLoading.value &&
                conversations.isEmpty &&
                people.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 90),
                child: Column(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 46,
                      color: c.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No chats yet. Start a conversation from People.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textMuted),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String label, AppPalette c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: c.textMuted,
        ),
      ),
    );
  }

  Widget _buildConversationTile(InboxConversation conv, AppPalette c) {
    final color =
        _avatarColors[conv.id.hashCode.abs() % _avatarColors.length];
    final currentId = controller.currentUserId;
    final mine = (conv.lastAuthorUserId ?? '').toLowerCase() == currentId &&
        currentId.isNotEmpty;
    final preview = _previewFor(conv, mine);

    return InkWell(
      onTap: () => _openConversation(conv),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            _avatar(conv.title, color, c, online: conv.isDirect ? conv.isOnline : null),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          conv.isGroup ? conv.title : conv.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ),
                      if (conv.isGroup)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Icon(
                            Icons.group,
                            size: 13,
                            color: c.textMuted,
                          ),
                        ),
                      if (conv.isRecord && conv.recordType != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: c.primarySoft,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              conv.displayType,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: c.infoText,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (mine)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.done_all,
                            size: 14,
                                                            color: (conv.lastReceiptStatus ?? '').toLowerCase() ==
                                    'read'
                                ? const Color(0xFF0EA5E9)
                                : c.textMuted,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: conv.unreadCount > 0
                                ? c.text
                                : c.textSecondary,
                            fontWeight: conv.unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTime(conv.lastMessageAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: conv.unreadCount > 0
                        ? c.primaryStrong
                        : c.textMuted,
                    fontWeight: conv.unreadCount > 0
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 5),
                if (conv.unreadCount > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryStrong,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      conv.unreadCount > 99 ? '99+' : '${conv.unreadCount}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _previewFor(InboxConversation conv, bool mine) {
    final body = (conv.lastBody ?? '').trim();
    if (body.isEmpty) {
      if (conv.isDirect) return 'Tap to chat';
      return conv.isRecord ? 'Internal discussion' : 'No messages yet';
    }
    if (conv.isGroup && !mine && (conv.lastAuthorName ?? '').isNotEmpty) {
      return '${conv.lastAuthorName}: $body';
    }
    return body;
  }

  Widget _buildPersonTile(ChatUser user, AppPalette c) {
    final color =
        _avatarColors[user.id.hashCode.abs() % _avatarColors.length];
    return InkWell(
      onTap: () => _openPerson(user),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            _avatar(user.fullName, color, c, online: user.isOnline),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.isOnline
                        ? 'Online'
                        : (user.role ?? user.email ?? 'Tap to chat'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                                                color: user.isOnline
                          ? const Color(0xFF16A34A)
                          : c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (controller.canPost)
              Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: c.textMuted,
              ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String name, Color color, AppPalette c, {bool? online}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            _initials(name),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        if (online != null)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: online
                    ? const Color(0xFF22C55E)
                    : c.textMuted,
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
