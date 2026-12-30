import 'package:aayuemployeetracking/controllers/theme/theme_controller.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class MoreView extends StatelessWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final themeController = Get.find<ThemeController>();

    return Scaffold(
      backgroundColor: c.pageMuted,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  'APPEARANCE',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: c.textMuted,
                  ),
                ),
              ),
              Obx(() {
                final followsSystem = themeController.followsSystem;
                final dark = themeController.isDark(context);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ThemeCard(
                      dark: dark,
                      followsSystem: followsSystem,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        themeController.toggle(context);
                      },
                    ),
                    if (!followsSystem)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: TextButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            themeController.followSystem();
                          },
                          icon: const Icon(
                            Icons.brightness_auto_rounded,
                            size: 17,
                          ),
                          label: const Text('Follow phone setting'),
                          style: TextButton.styleFrom(
                            foregroundColor: c.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            textStyle: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 28),
              Center(
                child: Text(
                  'AayuDesk · Version 1.0.0',
                  style: TextStyle(fontSize: 11.5, color: c.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.dark,
    required this.followsSystem,
    required this.onTap,
  });

  final bool dark;
  final bool followsSystem;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final subtitle = followsSystem
        ? (dark ? 'Dark · follows phone setting' : 'Light · follows phone setting')
        : (dark ? 'Dark theme is on' : 'Light theme is on');

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: dark
                    ? Colors.black.withValues(alpha: 0.30)
                    : const Color(0x0A0F172A),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: c.primary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dark mode',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _AnimatedThemeSwitch(dark: dark),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sun / moon switch with a sliding thumb, rotating icons and twinkling stars.
class _AnimatedThemeSwitch extends StatefulWidget {
  const _AnimatedThemeSwitch({required this.dark});

  final bool dark;

  @override
  State<_AnimatedThemeSwitch> createState() => _AnimatedThemeSwitchState();
}

class _AnimatedThemeSwitchState extends State<_AnimatedThemeSwitch>
    with SingleTickerProviderStateMixin {
  static const double _width = 76;
  static const double _height = 40;
  static const double _thumbSize = 32;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: widget.dark ? 1 : 0,
  );

  @override
  void didUpdateWidget(covariant _AnimatedThemeSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dark != widget.dark) {
      if (widget.dark) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final raw = _controller.value;
        final slide = Curves.easeOutBack.transform(raw).clamp(0.0, 1.15);
        final fade = Curves.easeInOut.transform(raw);

        final trackStart = Color.lerp(
          const Color(0xFF7DD3FC),
          const Color(0xFF1E1B4B),
          fade,
        )!;
        final trackEnd = Color.lerp(
          const Color(0xFF38BDF8),
          const Color(0xFF312E81),
          fade,
        )!;
        final glow = Color.lerp(
          const Color(0x55F59E0B),
          const Color(0x556366F1),
          fade,
        )!;
        final thumbStart = Color.lerp(
          const Color(0xFFFEF3C7),
          const Color(0xFFE0E7FF),
          fade,
        )!;
        final thumbEnd = Color.lerp(
          const Color(0xFFF59E0B),
          const Color(0xFF818CF8),
          fade,
        )!;

        final travel = _width - _thumbSize - 8;
        final thumbLeft = 4 + travel * slide;
        final starOpacity = ((raw - 0.35) / 0.65).clamp(0.0, 1.0);

        return SizedBox(
          width: _width,
          height: _height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Track
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [trackStart, trackEnd],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: glow,
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
              // Stars on the night side
              Positioned(
                left: 11,
                top: 9,
                child: _star(4.5, starOpacity),
              ),
              Positioned(
                left: 23,
                top: 20,
                child: _star(3, starOpacity * 0.9),
              ),
              Positioned(
                left: 16,
                bottom: 7,
                child: _star(2.5, starOpacity * 0.75),
              ),
              // Sliding thumb
              Positioned(
                left: thumbLeft,
                top: 4,
                child: Container(
                  width: _thumbSize,
                  height: _thumbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [thumbStart, thumbEnd],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Sun
                      Opacity(
                        opacity: (1 - fade).clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: fade * 1.2,
                          child: const Icon(
                            Icons.wb_sunny_rounded,
                            size: 19,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                      // Moon
                      Opacity(
                        opacity: fade.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: (1 - fade) * -0.9,
                          child: const Icon(
                            Icons.dark_mode_rounded,
                            size: 18,
                            color: Color(0xFF3730A3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _star(double size, double opacity) {
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: 0.4 + 0.6 * opacity,
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
