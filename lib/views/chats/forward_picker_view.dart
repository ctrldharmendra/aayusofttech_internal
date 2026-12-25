import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_conversation_controller.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForwardPickerView extends StatefulWidget {
  const ForwardPickerView({
    super.key,
    required this.messageId,
    required this.conversationController,
  });

  final String messageId;
  final ChatConversationController conversationController;

  @override
  State<ForwardPickerView> createState() => _ForwardPickerViewState();
}

class _ForwardPickerViewState extends State<ForwardPickerView> {
  final ChatControllers inbox = Get.find<ChatControllers>();
  final Set<String> selectedConversations = {};
  final Set<String> selectedUsers = {};
  bool sending = false;

  Future<void> _send() async {
    if (sending) return;
    if (selectedConversations.isEmpty && selectedUsers.isEmpty) {
      Get.snackbar('Forward', 'Pick at least one chat or person.');
      return;
    }
    setState(() => sending = true);
    final ok = await widget.conversationController.forwardMessage(
      widget.messageId,
      conversationIds: selectedConversations.toList(),
      userIds: selectedUsers.toList(),
    );
    if (!mounted) return;
    setState(() => sending = false);
    if (ok) {
      Get.back();
      Get.snackbar('Forward', 'Message forwarded.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMidBright,
      appBar: AppBar(
        title: const Text('Forward to'),
        backgroundColor: AppColors.appBarBg,
        actions: [
          TextButton(
            onPressed: sending ? null : _send,
            child: sending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Send'),
          ),
        ],
      ),
      body: Obx(() {
        final conversations = inbox.conversations.toList();
        final users = inbox.users
            .where((u) => u.id.toLowerCase() != inbox.currentUserId)
            .toList();
        return ListView(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Text(
                'CHATS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
            if (conversations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('No existing chats'),
              )
            else
              for (final c in conversations)
                CheckboxListTile(
                  value: selectedConversations.contains(c.id),
                  title: Text(c.title),
                  subtitle: Text(c.displayType),
                  onChanged: sending
                      ? null
                      : (v) {
                          setState(() {
                            if (v == true) {
                              selectedConversations.add(c.id);
                            } else {
                              selectedConversations.remove(c.id);
                            }
                          });
                        },
                ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Text(
                'PEOPLE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
            for (final u in users)
              CheckboxListTile(
                value: selectedUsers.contains(u.id),
                title: Text(u.fullName),
                subtitle: u.email != null ? Text(u.email!) : null,
                onChanged: sending
                    ? null
                    : (v) {
                        setState(() {
                          if (v == true) {
                            selectedUsers.add(u.id);
                          } else {
                            selectedUsers.remove(u.id);
                          }
                        });
                      },
              ),
            const SizedBox(height: 24),
          ],
        );
      }),
    );
  }
}
