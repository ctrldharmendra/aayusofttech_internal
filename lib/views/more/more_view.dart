// import 'package:aayuemployeetracking/controllers/theme/theme_controller.dart';
// import 'package:aayuemployeetracking/utils/app_theme.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';

// class MoreView extends StatelessWidget {
//   const MoreView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final c = context.colors;
//     final themeController = Get.find<ThemeController>();

//     return Scaffold(
//       backgroundColor: c.pageMuted,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: const EdgeInsets.only(left: 4, bottom: 10),
//                 child: Text(
//                   'APPEARANCE',
//                   style: TextStyle(
//                     fontSize: 11.5,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 1,
//                     color: c.textMuted,
//                   ),
//                 ),
//               ),
//               Obx(() {
//                 final followsSystem = themeController.followsSystem;
//                 final dark = themeController.isDark(context);
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _ThemeCard(
//                       dark: dark,
//                       followsSystem: followsSystem,
//                       onTap: () {
//                         HapticFeedback.selectionClick();
//                         themeController.toggle(context);
//                       },
//                     ),
//                     if (!followsSystem)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 6, left: 4),
//                         child: TextButton.icon(
//                           onPressed: () {
//                             HapticFeedback.selectionClick();
//                             themeController.followSystem();
//                           },
//                           icon: const Icon(
//                             Icons.brightness_auto_rounded,
//                             size: 17,
//                           ),
//                           label: const Text('Follow phone setting'),
//                           style: TextButton.styleFrom(
//                             foregroundColor: c.primary,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 4,
//                             ),
//                             minimumSize: Size.zero,
//                             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                             textStyle: const TextStyle(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ),
//                   ],
//                 );
//               }),
//               const SizedBox(height: 28),
//               Center(
//                 child: Text(
//                   'AayuDesk · Version 1.0.0',
//                   style: TextStyle(fontSize: 11.5, color: c.textMuted),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _ThemeCard extends StatelessWidget {
//   const _ThemeCard({
//     required this.dark,
//     required this.followsSystem,
//     required this.onTap,
//   });

//   final bool dark;
//   final bool followsSystem;
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     final c = context.colors;
//     final subtitle = followsSystem
//         ? (dark ? 'Dark · follows phone setting' : 'Light · follows phone setting')
//         : (dark ? 'Dark theme is on' : 'Light theme is on');

//     return Material(
//       color: c.surface,
//       borderRadius: BorderRadius.circular(22),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(22),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(22),
//             border: Border.all(color: c.border),
//             boxShadow: [
//               BoxShadow(
//                 color: dark
//                     ? Colors.black.withValues(alpha: 0.30)
//                     : const Color(0x0A0F172A),
//                 blurRadius: 16,
//                 offset: const Offset(0, 6),
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 46,
//                 height: 46,
//                 decoration: BoxDecoration(
//                   color: c.primarySoft,
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Icon(
//                   dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
//                   color: c.primary,
//                   size: 23,
//                 ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Dark mode',
//                       style: TextStyle(
//                         fontSize: 15.5,
//                         fontWeight: FontWeight.w700,
//                         color: c.text,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       subtitle,
//                       style: TextStyle(
//                         fontSize: 12.5,
//                         fontWeight: FontWeight.w500,
//                         color: c.textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 10),
//               _AnimatedThemeSwitch(dark: dark),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// Sun / moon switch with a sliding thumb, rotating icons and twinkling stars.
// class _AnimatedThemeSwitch extends StatefulWidget {
//   const _AnimatedThemeSwitch({required this.dark});

//   final bool dark;

//   @override
//   State<_AnimatedThemeSwitch> createState() => _AnimatedThemeSwitchState();
// }

// class _AnimatedThemeSwitchState extends State<_AnimatedThemeSwitch>
//     with SingleTickerProviderStateMixin {
//   static const double _width = 76;
//   static const double _height = 40;
//   static const double _thumbSize = 32;

//   late final AnimationController _controller = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 520),
//     value: widget.dark ? 1 : 0,
//   );

//   @override
//   void didUpdateWidget(covariant _AnimatedThemeSwitch oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.dark != widget.dark) {
//       if (widget.dark) {
//         _controller.forward();
//       } else {
//         _controller.reverse();
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (context, _) {
//         final raw = _controller.value;
//         final slide = Curves.easeOutBack.transform(raw).clamp(0.0, 1.15);
//         final fade = Curves.easeInOut.transform(raw);

//         final trackStart = Color.lerp(
//           const Color(0xFF7DD3FC),
//           const Color(0xFF1E1B4B),
//           fade,
//         )!;
//         final trackEnd = Color.lerp(
//           const Color(0xFF38BDF8),
//           const Color(0xFF312E81),
//           fade,
//         )!;
//         final glow = Color.lerp(
//           const Color(0x55F59E0B),
//           const Color(0x556366F1),
//           fade,
//         )!;
//         final thumbStart = Color.lerp(
//           const Color(0xFFFEF3C7),
//           const Color(0xFFE0E7FF),
//           fade,
//         )!;
//         final thumbEnd = Color.lerp(
//           const Color(0xFFF59E0B),
//           const Color(0xFF818CF8),
//           fade,
//         )!;

//         final travel = _width - _thumbSize - 8;
//         final thumbLeft = 4 + travel * slide;
//         final starOpacity = ((raw - 0.35) / 0.65).clamp(0.0, 1.0);

//         return SizedBox(
//           width: _width,
//           height: _height,
//           child: Stack(
//             clipBehavior: Clip.none,
//             children: [
//               // Track
//               Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(999),
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [trackStart, trackEnd],
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: glow,
//                       blurRadius: 12,
//                       offset: const Offset(0, 3),
//                     ),
//                   ],
//                 ),
//               ),
//               // Stars on the night side
//               Positioned(
//                 left: 11,
//                 top: 9,
//                 child: _star(4.5, starOpacity),
//               ),
//               Positioned(
//                 left: 23,
//                 top: 20,
//                 child: _star(3, starOpacity * 0.9),
//               ),
//               Positioned(
//                 left: 16,
//                 bottom: 7,
//                 child: _star(2.5, starOpacity * 0.75),
//               ),
//               // Sliding thumb
//               Positioned(
//                 left: thumbLeft,
//                 top: 4,
//                 child: Container(
//                   width: _thumbSize,
//                   height: _thumbSize,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [thumbStart, thumbEnd],
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withValues(alpha: 0.22),
//                         blurRadius: 6,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Stack(
//                     alignment: Alignment.center,
//                     children: [
//                       // Sun
//                       Opacity(
//                         opacity: (1 - fade).clamp(0.0, 1.0),
//                         child: Transform.rotate(
//                           angle: fade * 1.2,
//                           child: const Icon(
//                             Icons.wb_sunny_rounded,
//                             size: 19,
//                             color: Color(0xFF92400E),
//                           ),
//                         ),
//                       ),
//                       // Moon
//                       Opacity(
//                         opacity: fade.clamp(0.0, 1.0),
//                         child: Transform.rotate(
//                           angle: (1 - fade) * -0.9,
//                           child: const Icon(
//                             Icons.dark_mode_rounded,
//                             size: 18,
//                             color: Color(0xFF3730A3),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _star(double size, double opacity) {
//     return Opacity(
//       opacity: opacity,
//       child: Transform.scale(
//         scale: 0.4 + 0.6 * opacity,
//         child: Container(
//           width: size,
//           height: size,
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             shape: BoxShape.circle,
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:aayuemployeetracking/controllers/theme/theme_controller.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:flutter/gestures.dart';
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 10),
                child: Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              Obx(() {
                final followsSystem = themeController.followsSystem;
                final dark = themeController.isDark(context);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ArcheryThemeCard(
                      dark: dark,
                      onHit: () => themeController.toggle(context),
                    ),
                    if (!followsSystem)
                      TextButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          themeController.followSystem();
                        },
                        icon: const Icon(
                          Icons.brightness_auto_rounded,
                          size: 17,
                        ),
                        label: const Text('Follow phone setting'),
                        style: TextButton.styleFrom(foregroundColor: c.primary),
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

/// Wins the drag immediately, so the page doesn't scroll while aiming.
class _EagerPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _ArcheryThemeCard extends StatefulWidget {
  const _ArcheryThemeCard({required this.dark, required this.onHit});

  final bool dark;
  final VoidCallback onHit;

  @override
  State<_ArcheryThemeCard> createState() => _ArcheryThemeCardState();
}

class _ArcheryThemeCardState extends State<_ArcheryThemeCard>
    with TickerProviderStateMixin {
  static const double _height = 270;

  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  late final AnimationController _shot =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1400),
        )
        ..addListener(_checkImpact)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) {
            setState(() {
              _flying = false;
              _shot.reset();
            });
          }
        });

  Offset _drag = Offset.zero;
  double _power = 0;
  double _angle = 0; // 0 = straight up, positive = to the right
  bool _locked = false;
  bool _flying = false;
  bool _willHit = false;
  bool _impactDone = false;
  bool _targetWasDark = false;

  void _update(Offset delta, double targetAngle) {
    if (_flying) return;
    _drag += delta;
    final dy = math.max(0.0, _drag.dy);
    final power = (Offset(_drag.dx, dy).distance / 90).clamp(0.0, 1.0);
    var angle = dy + _drag.dx.abs() < 4
        ? 0.0
        : math.atan2(-_drag.dx, math.max(dy, 1)).clamp(-1.2, 1.2);
    // Gentle aim assist
    final locked = power > 0.45 && (angle - targetAngle).abs() < 0.14;
    if (locked) angle = targetAngle;
    if (locked && !_locked) HapticFeedback.mediumImpact();
    if ((power * 8).floor() != (_power * 8).floor()) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _power = power;
      _angle = angle;
      _locked = locked;
    });
  }

  void _release() {
    if (_flying) return;
    if (_power < 0.25) {
      setState(_resetAim);
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _flying = true;
      _willHit = _locked;
      _impactDone = false;
      _targetWasDark = widget.dark;
      _drag = Offset.zero;
      _locked = false;
    });
    _shot.forward(from: 0);
  }

  void _resetAim() {
    _drag = Offset.zero;
    _power = 0;
    _angle = 0;
    _locked = false;
  }

  void _checkImpact() {
    if (_willHit && !_impactDone && _shot.value >= _ArcheryPainter.impactAt) {
      _impactDone = true;
      HapticFeedback.heavyImpact();
      widget.onHit();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _shot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final target = Offset(width - 58, 62);
        final pivot = Offset(width / 2, _height - 100);
        final targetAngle = math.atan2(
          target.dx - pivot.dx,
          pivot.dy - target.dy,
        );

        return Semantics(
          button: true,
          label: widget.dark ? 'Switch to light theme' : 'Switch to dark theme',
          onTap: widget.onHit,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              width: width,
              height: _height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: widget.dark ? 1 : 0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeInOutCubic,
                      builder: (context, night, _) => AnimatedBuilder(
                        animation: Listenable.merge([_idle, _shot]),
                        builder: (context, _) => CustomPaint(
                          painter: _ArcheryPainter(
                            night: night,
                            dark: widget.dark,
                            targetWasDark: _targetWasDark,
                            idle: _idle.value,
                            shot: _shot.value,
                            flying: _flying,
                            willHit: _willHit,
                            power: _power,
                            angle: _angle,
                            locked: _locked,
                            target: target,
                            pivot: pivot,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    top: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.dark ? 'Dark theme' : 'Light theme',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: widget.dark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pull the bow and hit the ${widget.dark ? 'sun' : 'moon'}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: widget.dark
                                ? Colors.white70
                                : const Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Touch area around the bow
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _height - 140,
                    bottom: 0,
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      gestures: {
                        _EagerPan:
                            GestureRecognizerFactoryWithHandlers<_EagerPan>(
                              _EagerPan.new,
                              (pan) => pan
                                ..onUpdate = ((d) =>
                                    _update(d.delta, targetAngle))
                                ..onEnd = ((_) => _release())
                                ..onCancel = (() => setState(_resetAim)),
                            ),
                      },
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: c.border),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ArcheryPainter extends CustomPainter {
  _ArcheryPainter({
    required this.night,
    required this.dark,
    required this.targetWasDark,
    required this.idle,
    required this.shot,
    required this.flying,
    required this.willHit,
    required this.power,
    required this.angle,
    required this.locked,
    required this.target,
    required this.pivot,
  });

  static const impactAt = 0.24;

  final double night, idle, shot, power, angle;
  final bool dark, targetWasDark, flying, willHit, locked;
  final Offset target, pivot;

  @override
  void paint(Canvas canvas, Size size) {
    _sky(canvas, size);

    final bob = Offset(0, math.sin(idle * 2 * math.pi) * 3);
    final hit = flying && willHit && shot >= impactAt;

    if (flying && willHit && !hit) {
      _body(canvas, target + bob, targetWasDark, 1);
    } else if (hit) {
      _burst(canvas, ((shot - impactAt) / 0.55).clamp(0.0, 1.0));
      final grow = ((shot - 0.55) / 0.45).clamp(0.0, 1.0);
      _body(canvas, target + bob, dark, Curves.elasticOut.transform(grow));
    } else {
      _body(canvas, target + bob, dark, 1);
    }

    if (locked) {
      canvas.drawCircle(
        target + bob,
        31 + math.sin(idle * 16 * math.pi) * 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
    }

    _bow(canvas);
    if (flying) _flight(canvas);
  }

  void _sky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(
              const Color(0xFF7DD3FC),
              const Color(0xFF0B1026),
              night,
            )!,
            Color.lerp(
              const Color(0xFFE0F2FE),
              const Color(0xFF312E81),
              night,
            )!,
          ],
        ).createShader(rect),
    );

    // Twinkling stars
    for (var i = 0; i < 28; i++) {
      final p = Offset((i * 97.0) % size.width, 8 + (i * 53.0) % 170);
      final twinkle = 0.5 + 0.5 * math.sin(idle * 2 * math.pi + i);
      canvas.drawCircle(
        p,
        0.8 + (i % 3) * 0.5,
        Paint()..color = Colors.white.withValues(alpha: night * twinkle),
      );
    }

    // Drifting clouds
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: lerpDouble(0.8, 0.08, night)!);
    for (var i = 0; i < 3; i++) {
      final x = ((idle * 24) + i * size.width / 2.4) % (size.width + 80) - 40;
      final y = 95.0 + (i % 2) * 40;
      final drift = math.sin(idle * 2 * math.pi + i * 2) * 6;
      final o = Offset(x - idle * 24 + drift, y);
      canvas.drawCircle(o, 12, cloud);
      canvas.drawCircle(o + const Offset(15, -5), 16, cloud);
      canvas.drawCircle(o + const Offset(31, 1), 11, cloud);
    }
  }

  /// isDarkTheme shows the sun (to shoot for light), otherwise the moon.
  void _body(Canvas canvas, Offset o, bool isDarkTheme, double scale) {
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.scale(scale);

    final glow = isDarkTheme
        ? const Color(0xFFFBBF24)
        : const Color(0xFFE0E7FF);
    canvas.drawCircle(
      Offset.zero,
      30,
      Paint()
        ..color = glow.withValues(alpha: 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    if (isDarkTheme) {
      final ray = Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5 + idle * math.pi / 5;
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(dir * 27, dir * 35, ray);
      }
      canvas.drawCircle(
        Offset.zero,
        22,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.4, -0.4),
            colors: [Color(0xFFFEF08A), Color(0xFFF97316)],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 22)),
      );
    } else {
      final moon = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 23)),
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(11, -8), radius: 19)),
      );
      canvas.drawPath(moon, Paint()..color = const Color(0xFFF1F5F9));
      canvas.drawCircle(
        const Offset(-11, 7),
        3.5,
        Paint()..color = const Color(0xFFCBD5E1),
      );
    }
    canvas.restore();
  }

  void _bow(Canvas canvas) {
    final p = flying ? 0.0 : power;
    // String vibrates after release
    final wobble = flying
        ? math.sin(shot * 120) * math.exp(-shot * 14) * 12
        : 0.0;
    final ink = Color.lerp(const Color(0xFF334155), Colors.white, night)!;

    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);

    final tipX = 82 - 16 * p;
    final tipY = 10 + 22 * p;
    final nock = Offset(0, tipY + p * 56 + wobble);

    final limbs = Path()
      ..moveTo(-tipX, tipY)
      ..cubicTo(-62, -12 + 6 * p, -28, -4, 0, -14)
      ..cubicTo(28, -4, 62, -12 + 6 * p, tipX, tipY);
    canvas.drawPath(
      limbs,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF92400E),
    );
    canvas.drawLine(
      const Offset(-10, -11.5),
      const Offset(10, -11.5),
      Paint()
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF451A03),
    );

    final string = Paint()
      ..strokeWidth = 1.6
      ..color = ink;
    canvas.drawLine(Offset(-tipX, tipY), nock, string);
    canvas.drawLine(Offset(tipX, tipY), nock, string);

    if (!flying) {
      // Dotted aim guide
      if (p > 0.1) {
        for (var y = nock.dy - 130; y > -170; y -= 14) {
          canvas.drawCircle(
            Offset(0, y),
            2,
            Paint()..color = ink.withValues(alpha: 0.55 * p),
          );
        }
      }
      _arrow(canvas, nock, 1);
    } else if (shot > 0.75) {
      // Fresh arrow slides into place
      final t = Curves.easeOutCubic.transform((shot - 0.75) / 0.25);
      _arrow(canvas, nock + Offset(0, 24 * (1 - t)), t);
    }
    canvas.restore();
  }

  /// Draws an arrow pointing up, with its tail at [tail].
  void _arrow(Canvas canvas, Offset tail, double alpha) {
    final head = tail - const Offset(0, 112);
    Paint fill(Color color) => Paint()..color = color.withValues(alpha: alpha);

    canvas.drawLine(
      tail,
      head,
      fill(const Color(0xFFB45309))..strokeWidth = 3.5,
    );
    canvas.drawPath(
      Path()
        ..moveTo(head.dx, head.dy - 14)
        ..lineTo(head.dx - 7, head.dy + 3)
        ..lineTo(head.dx + 7, head.dy + 3)
        ..close(),
      fill(const Color(0xFF64748B)),
    );
    for (final side in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(tail.dx, tail.dy - 24)
          ..lineTo(tail.dx + side * 9, tail.dy - 10)
          ..lineTo(tail.dx + side * 9, tail.dy + 2)
          ..lineTo(tail.dx, tail.dy - 8)
          ..close(),
        fill(const Color(0xFFE11D48)),
      );
    }
  }

  void _flight(Canvas canvas) {
    final end = willHit ? impactAt : 0.4;
    if (shot >= end) return;
    final t = shot / end;

    final dir = Offset(math.sin(angle), -math.cos(angle));
    final start = pivot - dir * 30; // roughly where the tail was
    final distance = willHit ? (target - start).distance - 112 : 460.0;
    final tail = start + dir * (distance * t);

    canvas.drawLine(
      tail - dir * (60 * t),
      tail,
      Paint()
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.6),
    );

    canvas.save();
    canvas.translate(tail.dx, tail.dy);
    canvas.rotate(angle);
    _arrow(canvas, Offset.zero, 1);
    canvas.restore();
  }

  void _burst(Canvas canvas, double t) {
    if (t >= 1) return;
    final eased = Curves.easeOutCubic.transform(t);
    final color = targetWasDark
        ? const Color(0xFFF59E0B)
        : const Color(0xFFE0E7FF);

    canvas.drawCircle(
      target,
      20 + 90 * eased,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * (1 - t)
        ..color = color.withValues(alpha: 1 - t),
    );
    for (var i = 0; i < 18; i++) {
      final a = i * math.pi * 2 / 18;
      final r = eased * (45 + (i % 3) * 22);
      final o = target + Offset(math.cos(a) * r, math.sin(a) * r + 40 * t * t);
      canvas.drawCircle(o, (2 + i % 3 * 1.5) * (1 - t), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcheryPainter oldDelegate) => true;
}
