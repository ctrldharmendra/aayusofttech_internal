import 'package:aayuemployeetracking/controllers/attendence/attendence_controller.dart';
import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/skeletons/dashboard_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final Authcontroller authController = Get.find<Authcontroller>();
    final AttendenceController attendenceController = Get.find<AttendenceController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.wait([
        authController.authMe(),
        attendenceController.userSummary(),
      ]);
    });

    return Scaffold(
      backgroundColor: AppColors.bgMidBright,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            authController.authMe(),
            attendenceController.userSummary(),
          ]);
        },
        child: SizedBox(
          width: double.infinity,
          child: Obx(() {
            if (authController.isLoading.value ||
                attendenceController.isLoading.value) {
              return const DashboardSkeleton();
            }
        
            final user = authController.currentUser.value?.data;
            final rawSummary = attendenceController.summaryOfUser.value?.data;
            final summary = rawSummary is Map ? Map<String, dynamic>.from(rawSummary) : <String, dynamic>{};
            final attendanceToday = summary['attendanceToday'] is Map ? Map<String, dynamic>.from(summary['attendanceToday']) : <String, dynamic>{};
        
                print("${summary} SUMMARY");
        
            final bool isCheckedIn = attendanceToday['canCheckOut'] == true;
            final String checkTime =(summary['checkInTime'] ?? summary['checkOutTime'] ?? '--:--').toString();



            // Format workedMinutes (e.g., 321 -> "Worked 5h 21m · Office clock")
final int workedMinutes = (attendanceToday['workedMinutes'] as num?)?.toInt() ?? 0;
final int hours = workedMinutes ~/ 60;
final int mins = workedMinutes % 60;
final String workedSummary = 'Worked ${hours}h ${mins}m · Office clock';

// Extract HH:mm from ISO string like "2026-12-25T10:40:17.573"
String formatClockTime(dynamic raw) {
  if (raw == null) return '--:--';
  final dt = DateTime.tryParse(raw.toString());
  if (dt == null) return '--:--';
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

final String statusLabel = (attendanceToday['status'] ?? (isCheckedIn ? 'Present' : 'Checked out')).toString();
final String checkTimeLabel = formatClockTime(
  isCheckedIn ? attendanceToday['clockIn'] : attendanceToday['clockOut'],
);
        
            return AttendanceHomeDashboardView(
              userName: (summary['fullName'] ?? 'Not Found').toString(),
              dateLabel: 'TODAY · FRI 25 DEC',
              isCheckedIn: isCheckedIn,
              statusLabel: statusLabel,
              checkTimeLabel: checkTime,
              workedSummary: workedSummary,
              openTasksCount: (summary['openTasks'] as num?)?.toInt() ?? 0,
              leaveCount: (summary['leaveCount'] as num?)?.toInt() ?? 0,
              toApproveCount: (summary['toApprove'] as num?)?.toInt() ?? 0,
              chatCount: (summary['unreadChats'] as num?)?.toInt() ?? 0,
              onCheckToggle: () {
                // Wire check-in / check-out API here
              },
              onNotificationsTap: () =>
                  Get.snackbar('Notifications', 'No new alerts'),
              onOpenTasksTap: () => debugPrint('Open Tasks tapped'),
              onLeaveTap: () => debugPrint('Leave tapped'),
              onToApproveTap: () => debugPrint('To Approve tapped'),
              onChatTap: () => debugPrint('Chat tapped'),
            );
          }),
        ),
      ),
    );
  }
}



// WIDGETS 
class AttendanceHomeDashboardView extends StatelessWidget {
  const AttendanceHomeDashboardView({
    super.key,
    required this.userName,
    required this.dateLabel,
    required this.isCheckedIn,
    required this.statusLabel,
    required this.checkTimeLabel,
    required this.workedSummary,
    required this.openTasksCount,
    required this.leaveCount,
    required this.toApproveCount,
    required this.chatCount,
    required this.onCheckToggle,
    this.onNotificationsTap,
    this.onOpenTasksTap,
    this.onLeaveTap,
    this.onToApproveTap,
    this.onChatTap,
  });

  final String userName;
  final String dateLabel;
  final bool isCheckedIn;
  final String statusLabel;
  final String checkTimeLabel;
  final String workedSummary;
  final int openTasksCount;
  final int leaveCount;
  final int toApproveCount;
  final int chatCount;
  final VoidCallback onCheckToggle;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onOpenTasksTap;
  final VoidCallback? onLeaveTap;
  final VoidCallback? onToApproveTap;
  final VoidCallback? onChatTap;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            Appsize.screenPaddingHr,
            18,
            Appsize.screenPaddingHr,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting header + notification button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.6,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFFE5EAF2)),
                    ),
                    child: InkWell(
                      onTap: onNotificationsTap,
                      borderRadius: BorderRadius.circular(18),
                      child: const SizedBox(
                        width: 54,
                        height: 54,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF1E3A8A),
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Attendance check-in / check-out card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE6ECF4)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A0F172A),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dateLabel.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F8EF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            statusLabel,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isCheckedIn
                          ? 'Checked in · $checkTimeLabel'
                          : 'Checked out · $checkTimeLabel',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      workedSummary,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: onCheckToggle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isCheckedIn
                              ? const Color(0xFFE11D48)
                              : AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          isCheckedIn ? 'Check out' : 'Check in',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2x2 metric cards
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.05,
                children: [
                  _MetricCard(
                    label: 'OPEN TASKS',
                    value: '$openTasksCount',
                    icon: Icons.format_list_bulleted_rounded,
                    iconColor: const Color(0xFF2563EB),
                    iconBg: const Color(0xFFEEF3FF),
                    onTap: onOpenTasksTap,
                  ),
                  _MetricCard(
                    label: 'LEAVE',
                    value: '$leaveCount',
                    icon: Icons.calendar_today_rounded,
                    iconColor: const Color(0xFFB45309),
                    iconBg: const Color(0xFFFEF3E7),
                    onTap: onLeaveTap,
                  ),
                  _MetricCard(
                    label: 'TO APPROVE',
                    value: '$toApproveCount',
                    icon: Icons.check_rounded,
                    iconColor: const Color(0xFF16A34A),
                    iconBg: const Color(0xFFE9F8EF),
                    onTap: onToApproveTap,
                  ),
                  _MetricCard(
                    label: 'CHAT',
                    value: '$chatCount',
                    icon: Icons.chat_bubble_outline_rounded,
                    iconColor: const Color(0xFF7C3AED),
                    iconBg: const Color(0xFFF3EEFF),
                    onTap: onChatTap,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE6ECF4)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x080F172A),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const Spacer(),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}