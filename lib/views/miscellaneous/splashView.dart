import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/layouts/main_layout.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/utils/appString.dart';
import 'package:aayuemployeetracking/views/auth/loginView.dart';
import 'package:aayuemployeetracking/views/miscellaneous/onboarding_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final AnimationController snapController;
  late final Animation<double> dissolveProgress;
  late final Animation<double> glassScale;
  late final Animation<double> backdropBlur;

  Timer? _startSnapTimer;
  Timer? _navigateTimer;
  bool _isNavigating = false;

  @override
  void onInit() {
    super.onInit();

    snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );

    dissolveProgress = CurvedAnimation(
      parent: snapController,
      curve: Curves.easeInOutCubic,
    );

    glassScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: snapController,
        curve: Curves.easeOutCubic,
      ),
    );

    backdropBlur = Tween<double>(begin: 0.0, end: 12.0).animate(
      CurvedAnimation(
        parent: snapController,
        curve: Curves.easeInOut,
      ),
    );

    // Hold splash briefly, then trigger the snap dissolve
    _startSnapTimer = Timer(const Duration(milliseconds: 2000), () {
      triggerSnapAndNavigate();
    });
  }

  Future<void> triggerSnapAndNavigate() async {
    if (_isNavigating || isClosed) return;
    _isNavigating = true;

    await snapController.forward();

    _navigateTimer = Timer(const Duration(milliseconds: 80), () {
      if (isClosed) return;
      final storage = Get.find<Storagecontroller>();
      final accessToken = storage.getAccessToken();
      final onboardingDone = GetStorage().read('onboardingDone') == true;
      if (!onboardingDone) {
        Get.offAll(
          () => const OnboardingView(),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 250),
        );
      } else if (accessToken?.isNotEmpty ?? false) {
        Get.offAll(
          () => const MainLayout(),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 250),
        );
      } else {
        Get.offAll(
          () => Loginview(),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  @override
  void onClose() {
    _startSnapTimer?.cancel();
    _navigateTimer?.cancel();
    snapController.dispose();
    super.onClose();
  }
}

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});

  final SplashController _controller = Get.put(SplashController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: AnimatedBuilder(
        animation: _controller.snapController,
        builder: (context, _) {
          final t = _controller.dissolveProgress.value;
          // Image fades and drifts slightly as dust particles rise & scatter
          final imageOpacity = (1.0 - (t * 1.15)).clamp(0.0, 1.0);
          final driftX = 28.0 * t;
          final driftY = -24.0 * t;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Subtle dark-glass underlying tint so particles pop cleanly
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.bgDark,
                      AppColors.bgMid,
                      AppColors.bgDark,
                    ],
                  ),
                ),
              ),

              // Dissolving Splash Image + Glass Frost
              Transform.translate(
                offset: Offset(driftX, driftY),
                child: Transform.scale(
                  scale: _controller.glassScale.value,
                  child: Opacity(
                    opacity: imageOpacity,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(
                        sigmaX: _controller.backdropBlur.value * t,
                        sigmaY: _controller.backdropBlur.value * t,
                      ),
                      child: Image.asset(
                        Appstring.splash,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                ),
              ),

              // Liquid glass shimmer overlay during snap
              if (t > 0)
                IgnorePointer(
                  child: Opacity(
                    opacity: (sin(t * pi) * 0.45).clamp(0.0, 0.45),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: 6 + (10 * t),
                        sigmaY: 6 + (10 * t),
                      ),
                      child: Container(
                        color: AppColors.glassFill,
                      ),
                    ),
                  ),
                ),

              // Disintegrating ash / glass dust particles
              if (t > 0)
                IgnorePointer(
                  child: CustomPaint(
                    painter: _SnapParticlePainter(
                      progress: t,
                      primaryColor: AppColors.textPrimary,
                      accentColor: AppColors.secondary,
                    ),
                  ),
                ),

              // Optional subtle bottom glass pill using Appsize
              Positioned(
                left: Appsize.screenPaddingHr + Appsize.sVGap,
                right: Appsize.screenPaddingHr + Appsize.sVGap,
                bottom: Appsize.screenPaddingVr + Appsize.lVGap,
                child: Opacity(
                  opacity: (1.0 - (t * 1.4)).clamp(0.0, 1.0),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: Appsize.mVGap,
                            vertical: Appsize.sVGap,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.glassFillStrong,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 16,
                                color: AppColors.secondary,
                              ),
                              SizedBox(width: Appsize.sVGap),
                              const Text(
                                'Daily Activity • Tasks • Work Logs',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SnapParticle {
  final double normX;
  final double normY;
  final double size;
  final double vx;
  final double vy;
  final double delay;
  final bool isAccent;

  const _SnapParticle({
    required this.normX,
    required this.normY,
    required this.size,
    required this.vx,
    required this.vy,
    required this.delay,
    required this.isAccent,
  });
}

class _SnapParticlePainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color accentColor;

  static final List<_SnapParticle> _particles = _generateParticles(140);

  _SnapParticlePainter({
    required this.progress,
    required this.primaryColor,
    required this.accentColor,
  });

  static List<_SnapParticle> _generateParticles(int count) {
    final rng = Random(42); // Deterministic pattern across frames
    return List.generate(count, (i) {
      final x = rng.nextDouble();
      // Bias slightly toward right & upward drift like a snap wave
      final waveBias = (1.0 - x) * 0.25;
      return _SnapParticle(
        normX: x,
        normY: rng.nextDouble(),
        size: 1.6 + rng.nextDouble() * 3.4,
        vx: 35.0 + rng.nextDouble() * 95.0,
        vy: -30.0 - rng.nextDouble() * 90.0,
        delay: (waveBias + rng.nextDouble() * 0.35).clamp(0.0, 0.55),
        isAccent: i % 5 == 0,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in _particles) {
      final localT = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (localT <= 0.0 || localT >= 1.0) continue;

      // Fade in quickly as image fades out, then taper off to dust
      final alphaCurve = sin(localT * pi);
      final dx = p.normX * size.width + (p.vx * localT);
      final dy = p.normY * size.height + (p.vy * localT);
      final radius = p.size * (1.0 - (localT * 0.55));

      paint.color = (p.isAccent ? accentColor : primaryColor)
          .withValues(alpha: (alphaCurve * 0.85).clamp(0.0, 0.85));

      canvas.drawCircle(Offset(dx, dy), radius.clamp(0.6, 6.0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnapParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}