import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_conversation_controller.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatMembersView extends StatelessWidget {
  const ChatMembersView({super.key, required this.controller});

  final ChatConversationController controller;

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _addMembers(BuildContext context) async {
    final inbox = Get.find<ChatControllers>();
    final existing = (controller.detail.value?.members ?? [])
        .map((m) => m.userId.toLowerCase())
        .toSet();
    final candidates = inbox.users
        .where((u) => !existing.contains(u.id.toLowerCase()))
        .toList();
    if (candidates.isEmpty) {
      Get.snackbar('Add members', 'No more people to add.');
      return;
    }
    final selected = <String>{};
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Add members',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, selected.toList()),
                      child: const Text('Add'),
                    ),
                  ],
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: candidates
                        .map(
                          (u) => CheckboxListTile(
                            value: selected.contains(u.id),
                            title: Text(u.fullName),
                            onChanged: (v) => setSheet(() {
                              if (v == true) {
                                selected.add(u.id);
                              } else {
                                selected.remove(u.id);
                              }
                            }),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null && result.isNotEmpty) {
      final ok = await controller.addMembers(result);
      if (ok) Get.snackbar('Members', 'Members added.');
    }
  }

  Future<void> _confirmRemove(ChatMember member) async {
    final yes = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Remove member?'),
        content: Text('Remove ${member.fullName} from this conversation?'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Remove')),
        ],
      ),
    );
    if (yes == true) {
      await controller.removeMember(member.userId);
    }
  }

  Future<void> _leave() async {
    final inbox = Get.find<ChatControllers>();
    final yes = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Leave conversation?'),
        content: const Text('You will no longer see messages from this chat.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Leave')),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await controller.removeMember(inbox.currentUserId);
    if (ok) {
      Get.back(); // members view
      Get.back(); // conversation view
    }
  }

  Future<void> _delete() async {
    final yes = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete group?'),
        content: const Text('This deletes the group for everyone.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await controller.deleteGroup();
    if (ok) {
      Get.back(); // members view
      Get.back(); // conversation view
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inbox = Get.find<ChatControllers>();
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: const Text('Members'),
        backgroundColor: c.surface,
        actions: [
          Obx(() {
            if (!inbox.canManageChannel) return const SizedBox.shrink();
            return IconButton(
              tooltip: 'Add members',
              icon: const Icon(Icons.person_add_alt),
              onPressed: () => _addMembers(context),
            );
          }),
        ],
      ),
      body: Obx(() {
        final detail = controller.detail.value;
        final members = detail?.members ?? const <ChatMember>[];
        return Column(
          children: [
            Expanded(
              child: detail == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final isMe =
                            member.userId.toLowerCase() == inbox.currentUserId;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: c.primaryStrong,
                            child: Text(
                              _initials(member.fullName),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Row(
                            children: [
                              Flexible(child: Text(member.fullName)),
                              if (isMe) ...[
                                const SizedBox(width: 6),
                                const Text(
                                  '(You)',
                                  style: TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              ],
                            ],
                          ),
                          subtitle: member.email != null
                              ? Text(member.email!)
                              : Text(member.role),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (member.isOwner)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.primarySoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Owner',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: c.infoText,
                                    ),
                                  ),
                                ),
                              if (!isMe && inbox.canManageChannel)
                                IconButton(
                                  icon: const Icon(Icons.person_remove_outlined),
                                  onPressed: () => _confirmRemove(member),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            if (!controller.isDirect)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _leave,
                          child: const Text('Leave'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (controller.isGroup && inbox.canManageChannel)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _delete,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.danger,
                            ),
                            child: const Text('Delete group'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}
