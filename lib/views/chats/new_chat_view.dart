import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/views/chats/chat_conversation_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NewChatView extends StatefulWidget {
  final bool groupOnly;
  const NewChatView({super.key, this.groupOnly = false});

  @override
  State<NewChatView> createState() => _NewChatViewState();
}

class _NewChatViewState extends State<NewChatView> {
  final ChatControllers controller = Get.find<ChatControllers>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final Set<String> selectedIds = {};
  bool isGroup = false;
  bool busy = false;
  String query = '';
  bool usersLoaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.groupOnly) isGroup = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUsers());
  }

  Future<void> _loadUsers() async {
    await controller.refreshUsers();
    if (mounted) setState(() => usersLoaded = true);
  }

  @override
  void dispose() {
    titleController.dispose();
    searchController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _openDirect(ChatUser user) async {
    if (busy) return;
    setState(() => busy = true);
    final id = await controller.openDirectConversation(user.id);
    if (!mounted) return;
    setState(() => busy = false);
    if (id == null || id.isEmpty) return;
    Get.off(
      () => ChatConversationView(
        conversationId: id,
        title: user.fullName,
        type: 'Direct',
        otherUserId: user.id,
        otherUserName: user.fullName,
      ),
    );
  }

  Future<void> _createGroup() async {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      Get.snackbar('Create group', 'Enter a group name.');
      return;
    }
    if (selectedIds.isEmpty) {
      Get.snackbar('Create group', 'Select at least one member.');
      return;
    }
    setState(() => busy = true);
    final id = await controller.createGroup(
      title: title,
      memberIds: selectedIds.toList(),
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (id == null || id.isEmpty) return;
    Get.off(
      () => ChatConversationView(
        conversationId: id,
        title: title,
        type: 'Channel',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMidBright,
      appBar: AppBar(
        title: Text((widget.groupOnly || isGroup) ? 'New Group' : 'New Chat'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textOnBright,
        elevation: 0.5,
        surfaceTintColor: Colors.white,
        actions: [
          if (isGroup)
            TextButton(
              onPressed: busy ? null : _createGroup,
              child: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create'),
            ),
        ],
      ),
      body: Obx(() {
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
        if (!controller.canPost) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'You do not have permission to start conversations.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final allUsers = controller.users
            .where((u) => u.id.toLowerCase() != controller.currentUserId)
            .toList()
          ..sort((a, b) {
            if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
            return a.fullName
                .toLowerCase()
                .compareTo(b.fullName.toLowerCase());
          });
        final q = query.trim().toLowerCase();
        final users = q.isEmpty
            ? allUsers
            : allUsers
                .where((u) =>
                    u.fullName.toLowerCase().contains(q) ||
                    (u.email ?? '').toLowerCase().contains(q))
                .toList();

        return Column(
          children: [
            if (controller.canManageChannel && !widget.groupOnly)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Direct'),
                      selected: !isGroup,
                      onSelected: (_) => setState(() => isGroup = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Group'),
                      selected: isGroup,
                      onSelected: (_) => setState(() => isGroup = true),
                    ),
                  ],
                ),
              ),
            if (isGroup)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Group name',
                    prefixIcon: const Icon(Icons.group_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                controller: searchController,
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  hintText: 'Search people',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            searchController.clear();
                            setState(() => query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (isGroup && selectedIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${selectedIds.length} member${selectedIds.length == 1 ? '' : 's'} selected',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: !usersLoaded && allUsers.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : users.isEmpty
                      ? const Center(child: Text('No colleagues found'))
                      : RefreshIndicator(
                          onRefresh: _loadUsers,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: users.length,
                            itemBuilder: (context, index) {
                              final user = users[index];
                              final selected = selectedIds.contains(user.id);
                              return ListTile(
                                leading: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor:
                                          const Color(0xFF2563EB),
                                      child: Text(
                                        _initials(user.fullName),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: user.isOnline
                                              ? const Color(0xFF22C55E)
                                              : const Color(0xFFCBD5E1),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                title: Text(user.fullName),
                                subtitle: Text(
                                  user.isOnline
                                      ? 'Online'
                                      : (user.email ?? user.role ?? ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: user.isOnline
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                trailing: isGroup
                                    ? Checkbox(
                                        value: selected,
                                        onChanged: busy
                                            ? null
                                            : (v) {
                                                setState(() {
                                                  if (v == true) {
                                                    selectedIds.add(user.id);
                                                  } else {
                                                    selectedIds.remove(user.id);
                                                  }
                                                });
                                              },
                                      )
                                    : const Icon(Icons.chevron_right),
                                onTap: busy
                                    ? null
                                    : () {
                                        if (isGroup) {
                                          setState(() {
                                            if (selected) {
                                              selectedIds.remove(user.id);
                                            } else {
                                              selectedIds.add(user.id);
                                            }
                                          });
                                        } else {
                                          _openDirect(user);
                                        }
                                      },
                              );
                            },
                          ),
                        ),
            ),
          ],
        );
      }),
    );
  }
}
