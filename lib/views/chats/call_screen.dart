import 'package:aayuemployeetracking/controllers/chats/chat_call_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChatCallController>();
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1020),
        body: SafeArea(
          child: Obx(() {
            final incoming = controller.incomingCall.value;
            final active = controller.activeCall.value;
            final call = active ?? incoming;
            if (call == null) {
              return const SizedBox.shrink();
            }
            final isIncomingRinging = incoming != null && active == null;
            final isConnected = active?.isActive == true;
            final name = controller.otherPartyName;
            final status = isIncomingRinging
                ? 'Incoming call…'
                : isConnected
                    ? 'Connected'
                    : (controller.statusText.value.isEmpty
                        ? 'Ringing…'
                        : controller.statusText.value);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const Spacer(),
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: const Color(0xFF2563EB),
                    child: Text(
                      _initials(name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  if (isIncomingRinging)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _callButton(
                          icon: Icons.call_end,
                          color: const Color(0xFFEF4444),
                          label: 'Reject',
                          onTap: controller.rejectIncoming,
                        ),
                        _callButton(
                          icon: Icons.call,
                          color: const Color(0xFF22C55E),
                          label: 'Accept',
                          onTap: controller.acceptIncoming,
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        if (isConnected)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _callButton(
                                icon: controller.isMuted.value
                                    ? Icons.mic_off
                                    : Icons.mic,
                                color: controller.isMuted.value
                                    ? Colors.white
                                    : Colors.white24,
                                iconColor: controller.isMuted.value
                                    ? Colors.black
                                    : Colors.white,
                                label: controller.isMuted.value
                                    ? 'Unmute'
                                    : 'Mute',
                                onTap: controller.toggleMute,
                              ),
                              _callButton(
                                icon: controller.isSpeakerOn.value
                                    ? Icons.volume_up
                                    : Icons.volume_down,
                                color: controller.isSpeakerOn.value
                                    ? Colors.white
                                    : Colors.white24,
                                iconColor: controller.isSpeakerOn.value
                                    ? Colors.black
                                    : Colors.white,
                                label: 'Speaker',
                                onTap: controller.toggleSpeaker,
                              ),
                            ],
                          ),
                        const SizedBox(height: 28),
                        _callButton(
                          icon: Icons.call_end,
                          color: const Color(0xFFEF4444),
                          label: 'End',
                          onTap: controller.endCall,
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Widget _callButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
