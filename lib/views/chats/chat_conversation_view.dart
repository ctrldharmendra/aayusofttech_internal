import 'package:aayuemployeetracking/controllers/chats/chat_call_controller.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_conversation_controller.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/views/chats/chat_members_view.dart';
import 'package:aayuemployeetracking/views/chats/forward_picker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ChatConversationView extends StatefulWidget {
  const ChatConversationView({
    super.key,
    required this.conversationId,
    required this.title,
    required this.type,
    this.otherUserId,
    this.otherUserName,
    this.recordType,
    this.recordId,
  });

  final String conversationId;
  final String title;
  final String type;
  final String? otherUserId;
  final String? otherUserName;
  final String? recordType;
  final String? recordId;

  @override
  State<ChatConversationView> createState() => _ChatConversationViewState();
}

class _ChatConversationViewState extends State<ChatConversationView> {
  late final ChatConversationController controller;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();
  final Map<String, GlobalKey> _messageKeys = {};

  bool get _canPost => controller.canPost;

  @override
  void initState() {
    super.initState();
    controller = ChatConversationController(
      conversationId: widget.conversationId,
      initialTitle: widget.title,
      initialType: widget.type,
      otherUserId: widget.otherUserId,
      otherUserName: widget.otherUserName,
      recordType: widget.recordType,
      recordId: widget.recordId,
    );
    Get.put(controller, tag: widget.conversationId);
    scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.open();
    });
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    textController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    Get.delete<ChatConversationController>(
      tag: widget.conversationId,
      force: true,
    );
    super.dispose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 120) {
      controller.loadOlder();
    }
  }

  Future<void> _send() async {
    if (controller.isSending.value) return;
    final text = textController.text;
    if (text.trim().isEmpty && controller.pendingFiles.isEmpty) return;
    textController.clear();
    final ok = await controller.sendMessage(text);
    if (!ok && mounted) {
      textController.text = text;
    }
    if (ok && scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _startCall() async {
    final otherId = controller.otherMemberId;
    final otherName = controller.otherMemberName ?? 'Colleague';
    if (otherId == null || otherId.isEmpty) {
      Get.snackbar('Call', 'Could not find the other member.');
      return;
    }
    if (!Get.isRegistered<ChatCallController>()) {
      Get.put(ChatCallController(), permanent: true);
    }
    await Get.find<ChatCallController>().startCall(
      calleeUserId: otherId,
      calleeName: otherName,
    );
  }

  void _openMembers() {
    Get.to(() => ChatMembersView(controller: controller));
  }

  void _openForwardPicker(ChatMessage message) {
    Get.to(
      () => ForwardPickerView(
        messageId: message.id,
        conversationController: controller,
      ),
    );
  }

  Future<void> _confirmDeleteGroup() async {
    final yes = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete group?'),
        content: const Text('This deletes the group for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await controller.deleteGroup();
    if (ok) {
      Get.back();
    }
  }

  void _showSharedFiles() {
    controller.loadSharedFiles();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.6,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    Text(
                      'Shared files',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingFiles.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final files = controller.sharedFiles;
                  if (files.isEmpty) {
                    return const Center(
                      child: Text('No files shared in this chat yet.'),
                    );
                  }
                  return ListView.separated(
                    itemCount: files.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 68),
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return ListTile(
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Text(
                          file.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(_formatSize(file.fileSizeBytes)),
                        trailing: const Icon(Icons.download_outlined),
                        onTap: () => controller.downloadChatFile(file),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessageActions(ChatMessage message) {
    final mine =
        message.authorUserId.toLowerCase() == controller.currentUserId;
    final canPost = controller.canPost;
    final notDeleted = !message.isDeleted;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canPost && notDeleted)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final emoji
                          in ChatConversationController.reactionEmojis)
                        InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            controller.toggleReaction(message.id, emoji);
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (canPost && notDeleted)
                ListTile(
                  leading: const Icon(Icons.reply_outlined),
                  title: const Text('Reply'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    controller.setReply(message);
                    focusNode.requestFocus();
                  },
                ),
              if (canPost && notDeleted)
                ListTile(
                  leading: const Icon(Icons.forward_outlined),
                  title: const Text('Forward'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openForwardPicker(message);
                  },
                ),
              if (notDeleted && (message.body ?? '').trim().isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.copy_outlined),
                  title: const Text('Copy text'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Clipboard.setData(
                      ClipboardData(text: message.body ?? ''),
                    );
                    Get.snackbar('Chat', 'Copied to clipboard.');
                  },
                ),
              if (mine && notDeleted && canPost)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _editMessage(message);
                  },
                ),
              if (mine && notDeleted && canPost)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: AppColors.danger,
                  ),
                  title: const Text(
                    'Delete',
                    style: TextStyle(color: AppColors.danger),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmDeleteMessage(message);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editMessage(ChatMessage message) async {
    final editController = TextEditingController(text: message.body ?? '');
    final result = await Get.dialog<String>(
      AlertDialog(
        title: const Text('Edit message'),
        content: TextField(
          controller: editController,
          maxLines: 4,
          minLines: 1,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Message'),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: editController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      await controller.editMessage(message.id, result);
    }
  }

  Future<void> _confirmDeleteMessage(ChatMessage message) async {
    final yes = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete message?'),
        content: const Text('This message will be removed for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (yes == true) {
      await controller.deleteMessage(message.id);
    }
  }

  void _scrollToMessage(ChatMessage message) {
    final key = _messageKeys[message.id];
    final context = key?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 250),
        alignment: 0.4,
      );
    } else {
      Get.snackbar(
        'Chat',
        'That message is not on screen. Scroll up to load older messages.',
      );
    }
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
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final mm = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:$mm $period';
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _dayLabel(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  bool _sameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  IconData _fileIcon(String name) {
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    if (['png', 'jpg', 'jpeg', 'gif', 'webp'].contains(ext)) {
      return Icons.image_outlined;
    }
    if (ext == 'pdf') return Icons.picture_as_pdf_outlined;
    if (['doc', 'docx'].contains(ext)) return Icons.description_outlined;
    if (['xls', 'xlsx', 'csv'].contains(ext)) {
      return Icons.table_chart_outlined;
    }
    if (['ppt', 'pptx'].contains(ext)) return Icons.slideshow_outlined;
    if (ext == 'zip') return Icons.folder_zip_outlined;
    return Icons.insert_drive_file_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMidBright,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildComposer(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      surfaceTintColor: Colors.white,
      foregroundColor: AppColors.textOnBright,
      titleSpacing: 0,
      title: Obx(() {
        final detail = controller.detail.value;
        final online = controller.otherOnline;
        String subtitle;
        if (controller.isDirect) {
          subtitle = online ? 'Online' : 'Offline';
        } else if (controller.isGroup) {
          final count = detail?.members.length;
          subtitle = count != null ? '$count members' : 'Group';
        } else {
          subtitle = controller.initialType;
        }
        return Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFF2563EB),
              child: Text(
                _initials(controller.title),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOnBright,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (controller.isDirect)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            color: online
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFCBD5E1),
                            shape: BoxShape.circle,
                          ),
                        ),
                      Flexible(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
      actions: [
        if (controller.isDirect && _canPost)
          IconButton(
            tooltip: 'Voice call',
            icon: const Icon(Icons.call_outlined),
            onPressed: _startCall,
          ),
        if (!controller.isDirect)
          IconButton(
            tooltip: 'Members',
            icon: const Icon(Icons.group_outlined),
            onPressed: _openMembers,
          ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'files') _showSharedFiles();
            if (value == 'members') _openMembers();
            if (value == 'delete') _confirmDeleteGroup();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'files',
              child: Text('Shared files'),
            ),
            if (!controller.isDirect)
              const PopupMenuItem(
                value: 'members',
                child: Text('Members'),
              ),
            if (controller.isGroup && controller.canPost)
              const PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Delete group',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return Obx(() {
      if (controller.isLoading.value && controller.messages.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.value.isNotEmpty && controller.messages.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.error.value,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => controller.loadMessages(showLoading: true),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        );
      }
      final messages = controller.messages;
      if (messages.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.22),
            const Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'No messages yet. Say hello!',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        );
      }
      return ListView.builder(
        controller: scrollController,
        reverse: true,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        itemCount: messages.length + (controller.isLoadingOlder.value ? 1 : 0),
        itemBuilder: (context, index) {
          if (controller.isLoadingOlder.value && index == messages.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final chronologicalIndex = messages.length - 1 - index;
          final message = messages[chronologicalIndex];
          final previous = chronologicalIndex > 0
              ? messages[chronologicalIndex - 1]
              : null;
          final showDay = previous == null ||
              !_sameDay(previous.createdAt, message.createdAt);
          final key = _messageKeys.putIfAbsent(message.id, () => GlobalKey());
          return Column(
            key: key,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDay)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _dayLabel(message.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              _buildMessageBubble(message),
            ],
          );
        },
      );
    });
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final mine =
        message.authorUserId.toLowerCase() == controller.currentUserId;
    final isGroup = !controller.isDirect;
    final bubbleColor = mine
        ? const Color(0xFF2563EB)
        : const Color(0xFFF1F5F9);
    final textColor = mine ? Colors.white : AppColors.textOnBright;
    final mutedColor = mine ? Colors.white70 : AppColors.textMuted;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.80,
        ),
        child: Material(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          child: InkWell(
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(mine ? 16 : 4),
              bottomRight: Radius.circular(mine ? 4 : 16),
            ),
            onLongPress: () => _showMessageActions(message),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isGroup && !mine && !message.isDeleted)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        message.authorName,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  if (message.isForwarded)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.forward,
                            size: 13,
                            color: mutedColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Forwarded',
                            style: TextStyle(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.replyToMessageId != null)
                    _buildReplyQuote(message, mine),
                  if (message.isDeleted)
                    Text(
                      'This message was deleted',
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: mutedColor,
                      ),
                    )
                  else if ((message.body ?? '').trim().isNotEmpty)
                    Text(
                      message.body ?? '',
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.3,
                        color: textColor,
                      ),
                    ),
                  if (message.attachments.isNotEmpty)
                    for (final attachment in message.attachments)
                      _buildAttachmentChip(attachment, mine),
                  if (message.reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: message.reactions
                            .map((r) => _buildReactionChip(message, r, mine))
                            .toList(),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message.editedAt != null && !message.isDeleted)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            'edited',
                            style: TextStyle(
                              fontSize: 10,
                              color: mutedColor,
                            ),
                          ),
                        ),
                      Text(
                        _formatTime(message.createdAt),
                        style: TextStyle(
                          fontSize: 10.5,
                          color: mutedColor,
                        ),
                      ),
                      if (mine && !message.isDeleted) ...[
                        const SizedBox(width: 4),
                        _buildTicks(message.receiptStatus),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReplyQuote(ChatMessage message, bool mine) {
    final accent = mine ? Colors.white : const Color(0xFF2563EB);
    final textColor = mine ? Colors.white70 : AppColors.textMuted;
    String preview;
    if (message.replyToDeleted) {
      preview = 'This message was deleted';
    } else if ((message.replyToBody ?? '').trim().isNotEmpty) {
      preview = message.replyToBody!.trim();
    } else if (message.replyToHasAttachments) {
      preview = 'Attachment';
    } else {
      preview = '';
    }
    return InkWell(
      onTap: () {
        if (message.replyToMessageId != null) {
          final original = controller.messages
              .where((m) => m.id == message.replyToMessageId)
              .toList();
          if (original.isNotEmpty) {
            _scrollToMessage(original.first);
          } else {
            Get.snackbar(
              'Chat',
              'That message is not on screen. Scroll up to load older messages.',
            );
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.only(left: 8, top: 4, bottom: 4, right: 4),
        decoration: BoxDecoration(
          color: mine
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.white,
          border: Border(
            left: BorderSide(color: accent, width: 3),
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.replyToAuthorName ?? 'Reply',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: mine ? Colors.white : const Color(0xFF2563EB),
              ),
            ),
            if (preview.isNotEmpty)
              Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: textColor),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentChip(ChatAttachment attachment, bool mine) {
    final bg = mine
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.white;
    final fg = mine ? Colors.white : AppColors.textOnBright;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => controller.downloadAttachment(attachment),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_fileIcon(attachment.fileName), size: 18, color: fg),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (attachment.fileSizeBytes > 0)
                      Text(
                        _formatSize(attachment.fileSizeBytes),
                        style: TextStyle(
                          fontSize: 10.5,
                          color: mine ? Colors.white70 : AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.download_outlined, size: 17, color: fg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReactionChip(ChatMessage message, ChatReaction reaction, bool mine) {
    final chipBg = reaction.mine
        ? (mine ? Colors.white.withValues(alpha: 0.28) : const Color(0xFFDBEAFE))
        : (mine ? Colors.white.withValues(alpha: 0.14) : Colors.white);
    final borderColor = reaction.mine
        ? (mine ? Colors.white70 : const Color(0xFF93C5FD))
        : Colors.transparent;
    final textColor = mine ? Colors.white : AppColors.textOnBright;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: controller.canPost
          ? () => controller.toggleReaction(message.id, reaction.emoji)
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: chipBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          '${reaction.emoji} ${reaction.count}',
          style: TextStyle(fontSize: 12, color: textColor),
        ),
      ),
    );
  }

  Widget _buildTicks(String? receiptStatus) {
    final status = (receiptStatus ?? '').toLowerCase();
    final read = status == 'read';
    return Icon(
      Icons.done_all,
      size: 15,
      color: read ? const Color(0xFF22D3EE) : Colors.white60,
    );
  }

  Widget _buildComposer() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E9F0))),
      ),
      child: SafeArea(
        top: false,
        child: !controller.canPost
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'You can read this chat, but you do not have permission to send messages.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              )
            : Obx(() {
          final reply = controller.replyTarget.value;
          final files = controller.pendingFiles;
          final sending = controller.isSending.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (reply != null)
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE5E9F0)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Replying to ${reply.authorName}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            Text(
                              reply.isDeleted
                                  ? 'This message was deleted'
                                  : ((reply.body ?? '').trim().isNotEmpty
                                      ? reply.body!.trim()
                                      : 'Attachment'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cancel reply',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: controller.clearReply,
                      ),
                    ],
                  ),
                ),
              if (files.isNotEmpty)
                SizedBox(
                  height: 66,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    itemCount: files.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return Container(
                        padding: const EdgeInsets.only(left: 10, right: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _fileIcon(file.name),
                              size: 17,
                              color: AppColors.textOnBright,
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 130),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    _formatSize(file.sizeBytes),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              iconSize: 16,
                              padding: EdgeInsets.zero,
                              tooltip: 'Remove file',
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  controller.removePendingFile(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 8, 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Attach file',
                      icon: const Icon(Icons.attach_file),
                      onPressed: sending ? null : controller.pickFiles,
                    ),
                    Expanded(
                      child: TextField(
                        controller: textController,
                        focusNode: focusNode,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Type a message',
                          filled: true,
                          fillColor: const Color(0xFFF1F5F9),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 42,
                      height: 42,
                      child: Material(
                        color: const Color(0xFF2563EB),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: sending ? null : _send,
                          child: Center(
                            child: sending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
