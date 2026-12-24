import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:flutter/material.dart';

class DashboardSkeleton extends StatefulWidget {
  const DashboardSkeleton({super.key});

  @override
  State<DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..repeat();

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
        final t = _controller.value;
        final baseColor = const Color(0xFFE6EAF0);
        final highlightColor = const Color(0xFFF6F8FB);

        Widget bone({
          double? width,
          required double height,
          double radius = 6,
          EdgeInsetsGeometry? margin,
        }) {
          return Container(
            width: width,
            height: height,
            margin: margin,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment(-1.6 + t * 3.2, -0.3),
                end: Alignment(-0.6 + t * 3.2, 0.3),
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.1, 0.5, 0.9],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: Appsize.screenPaddingHr,
            vertical: 8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Illustration block (matches dash.webp footprint)
              bone(
                height: 235,
                radius: 12,
                margin: const EdgeInsets.only(top: 4, bottom: 14),
              ),

              // Main UserCard skeleton
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFECEFF4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile header row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bone(width: 54, height: 54, radius: 14),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: bone(height: 18, radius: 5),
                                  ),
                                  const SizedBox(width: 12),
                                  bone(width: 22, height: 22, radius: 6),
                                ],
                              ),
                              const SizedBox(height: 10),
                              bone(width: 195, height: 12, radius: 4),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 18),

                    // Username row
                    Row(
                      children: [
                        bone(width: 20, height: 20, radius: 10),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            bone(width: 66, height: 11, radius: 4),
                            const SizedBox(height: 7),
                            bone(width: 135, height: 14, radius: 4),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Tenant ID row
                    Row(
                      children: [
                        bone(width: 20, height: 20, radius: 4),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bone(width: 64, height: 11, radius: 4),
                              const SizedBox(height: 7),
                              bone(height: 14, radius: 4),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 18),

                    // Permissions footer row
                    Row(
                      children: [
                        bone(width: 20, height: 20, radius: 6),
                        const SizedBox(width: 10),
                        bone(width: 112, height: 14, radius: 4),
                        const Spacer(),
                        bone(width: 20, height: 14, radius: 6),
                        const SizedBox(width: 8),
                        bone(width: 104, height: 14, radius: 4),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}