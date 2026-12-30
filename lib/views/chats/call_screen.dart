import 'package:aayuemployeetracking/controllers/chats/chat_call_controller.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChatCallController>();
    return Obx(() {
      final incoming = controller.incomingCall.value;
      final active = controller.activeCall.value;
      final call = active ?? incoming;
      // The screen is being closed (or has no call): show a plain ending
      // state instead of an empty black scaffold.
      return PopScope(
        canPop: call == null,
        child: Scaffold(
          backgroundColor: const Color(0xFF0B1020),
          body: SafeArea(
            child: call == null
                ? const Center(
                    child: Text(
                      'Call ended',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  )
                : _CallBody(controller: controller, call: call),
          ),
        ),
      );
    });
  }
}

class _CallBody extends StatelessWidget {
  const _CallBody({required this.controller, required this.call});

  final ChatCallController controller;
  final ChatCall call;

  @override
  Widget build(BuildContext context) {
    final incoming = controller.incomingCall.value;
    final active = controller.activeCall.value;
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

    return Stack(
      children: [
        // Centered caller info, stays centered in every state.
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulsingAvatar(
                initials: _initials(name),
                pulse: isIncomingRinging,
              ),
              const SizedBox(height: 24),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                status,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        // Bottom controls, WhatsApp style.
        Positioned(
          left: 0,
          right: 0,
          bottom: 48,
          child: isIncomingRinging
              ? _IncomingControls(controller: controller)
              : _ActiveControls(controller: controller),
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class _IncomingControls extends StatelessWidget {
  const _IncomingControls({required this.controller});
  final ChatCallController controller;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 60 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Swipe up to answer or decline',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _SwipeCallButton(
              icon: Icons.call_end,
              color: const Color(0xFFEF4444),
              label: 'Decline',
              onTrigger: controller.rejectIncoming,
            ),
            _SwipeCallButton(
              icon: Icons.call,
              color: const Color(0xFF22C55E),
              label: 'Accept',
              onTrigger: controller.acceptIncoming,
            ),
          ],
        ),
      ],
    ),
  );
  }
}

class _ActiveControls extends StatelessWidget {
  const _ActiveControls({required this.controller});
  final ChatCallController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _TapCallButton(
                icon: controller.isMuted.value ? Icons.mic_off : Icons.mic,
                color: controller.isMuted.value
                    ? Colors.white
                    : Colors.white24,
                iconColor:
                    controller.isMuted.value ? Colors.black : Colors.white,
                label: controller.isMuted.value ? 'Unmute' : 'Mute',
                onTap: controller.toggleMute,
              ),
              _TapCallButton(
                icon: controller.isSpeakerOn.value
                    ? Icons.volume_up
                    : Icons.volume_down,
                color: controller.isSpeakerOn.value
                    ? Colors.white
                    : Colors.white24,
                iconColor:
                    controller.isSpeakerOn.value ? Colors.black : Colors.white,
                label: 'Speaker',
                onTap: controller.toggleSpeaker,
              ),
            ],
          ),
          const SizedBox(height: 28),
          _TapCallButton(
            icon: Icons.call_end,
            color: const Color(0xFFEF4444),
            iconColor: Colors.white,
            label: 'End',
            onTap: controller.endCall,
            size: 76,
          ),
        ],
      );
    });
  }
}

class _TapCallButton extends StatelessWidget {
  const _TapCallButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.iconColor = Colors.white,
    this.size = 68,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: iconColor, size: size * 0.42),
            ),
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

class _SwipeCallButton extends StatefulWidget {
  const _SwipeCallButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTrigger,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTrigger;

  @override
  State<_SwipeCallButton> createState() => _SwipeCallButtonState();
}

class _SwipeCallButtonState extends State<_SwipeCallButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  double _drag = 0;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_triggered) return;
    setState(() {
      _drag += d.delta.dy;
      if (_drag > 0) _drag = 0;
      if (_drag < -90) _drag = -90;
    });
  }

  void _onDragEnd(DragEndDetails d) {
    if (_triggered) return;
    final velocity = d.primaryVelocity ?? 0;
    if (velocity < -300 || _drag < -60) {
      _triggered = true;
      widget.onTrigger();
    }
    setState(() => _drag = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Animated swipe-up hint chevrons.
        SizedBox(
          height: 34,
          child: AnimatedBuilder(
            animation: _bounce,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_bounce.value);
              final offset = -6.0 * t + _drag * 0.25;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.translate(
                    offset: Offset(0, offset - 10),
                    child: Icon(
                      Icons.keyboard_arrow_up,
                      color: Colors.white.withValues(alpha: 0.25 + 0.15 * t),
                      size: 22,
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, offset),
                    child: Icon(
                      Icons.keyboard_arrow_up,
                      color: Colors.white.withValues(alpha: 0.5 + 0.25 * t),
                      size: 26,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Transform.translate(
          offset: Offset(0, _drag),
          child: GestureDetector(
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            // No onTap: only swipe triggers the action.
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(widget.icon, color: Colors.white, size: 34),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}


class _PulsingAvatar extends StatefulWidget {
  const _PulsingAvatar({
    required this.initials,
    required this.pulse,
  });

  final String initials;
  final bool pulse;

  @override
  State<_PulsingAvatar> createState() => _PulsingAvatarState();
}

class _PulsingAvatarState extends State<_PulsingAvatar>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.pulse) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat();
    } else if (!widget.pulse && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: 64,
      backgroundColor: const Color(0xFF2563EB),
      child: Text(
        widget.initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    if (!widget.pulse || _controller == null) return avatar;
    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, child) {
        final t = _controller!.value;
        final scale = 1.0 + 0.18 * (0.5 - (t - 0.5).abs());
        final opacity = 0.35 * (1 - t);
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale + 0.15,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF22C55E).withValues(alpha: opacity),
                    width: 3,
                  ),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: avatar,
    );
  }
}
