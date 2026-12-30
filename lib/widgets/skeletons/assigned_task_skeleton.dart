import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:flutter/material.dart';

class AssignedTasksSkeleton extends StatefulWidget {
  final int itemCount;

  const AssignedTasksSkeleton({super.key, this.itemCount = 3});

  @override
  State<AssignedTasksSkeleton> createState() => _AssignedTasksSkeletonState();
}

class _AssignedTasksSkeletonState extends State<AssignedTasksSkeleton>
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
        final c = context.colors;
        final t = _controller.value;
        final baseColor = c.surfaceAlt;
        final highlightColor = c.surfaceAlt2;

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

        return ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            Appsize.screenPaddingHr,
            12,
            Appsize.screenPaddingHr,
            24,
          ),
          children: [
            // Search bar skeleton
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E6EC)),
              ),
              child: Row(
                children: [
                  bone(width: 20, height: 20, radius: 10),
                  const SizedBox(width: 12),
                  bone(width: 185, height: 14, radius: 5),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Task cards
            for (var i = 0; i < widget.itemCount; i++) ...[
              _TaskCardSkeleton(
                bone: bone,
                twoLineDescription: i % 2 == 0,
              ),
              if (i < widget.itemCount - 1) const SizedBox(height: 14),
            ],
          ],
        );
      },
    );
  }
}

class _TaskCardSkeleton extends StatelessWidget {
  final Widget Function({
    double? width,
    required double height,
    double radius,
    EdgeInsetsGeometry? margin,
  }) bone;
  final bool twoLineDescription;

  const _TaskCardSkeleton({
    required this.bone,
    required this.twoLineDescription,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Task title
          bone(width: twoLineDescription ? 130 : 215, height: 18, radius: 5),
          const SizedBox(height: 10),

          // Project / subtitle
          bone(width: twoLineDescription ? 145 : 185, height: 13, radius: 4),
          const SizedBox(height: 14),

          // Description
          bone(height: 13, radius: 4),
          if (twoLineDescription) ...[
            const SizedBox(height: 7),
            bone(width: 245, height: 13, radius: 4),
          ],
          const SizedBox(height: 18),

          // Hours + status badge row
          Row(
            children: [
              bone(width: 17, height: 17, radius: 9),
              const SizedBox(width: 8),
              bone(width: 72, height: 13, radius: 4),
              const Spacer(),
              bone(width: 96, height: 30, radius: 15),
            ],
          ),
          const SizedBox(height: 16),

          // Log Work button
          bone(height: 46, radius: 12),
        ],
      ),
    );
  }
}