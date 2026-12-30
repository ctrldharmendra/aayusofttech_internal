import 'package:aayuemployeetracking/controllers/attendence/attendence_controller.dart';
import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/utils/apiConnect/apiConnect.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/utils/location_helper.dart';
import 'package:aayuemployeetracking/widgets/skeletons/dashboard_skeleton.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final Authcontroller authController = Get.find<Authcontroller>();
    final AttendenceController attendenceController =
        Get.find<AttendenceController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.wait([
        authController.authMe(),
        attendenceController.userSummary(),
      ]);
    });

    return Scaffold(
      backgroundColor: context.colors.background,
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
            final summary = rawSummary is Map
                ? Map<String, dynamic>.from(rawSummary)
                : <String, dynamic>{};
            final attendanceToday = summary['attendanceToday'] is Map
                ? Map<String, dynamic>.from(summary['attendanceToday'])
                : <String, dynamic>{};

            final bool canNotDoCheckInOrOut =
                !(attendanceToday['canCheckIn'] == true ||
                    attendanceToday['canCheckOut'] == true);
            final bool isCheckedIn = attendanceToday['canCheckOut'] == true;
            final String checkTime =
                (summary['checkInTime'] ?? summary['checkOutTime'] ?? '--:--')
                    .toString();

            // Format workedMinutes (e.g., 321 -> "Worked 5h 21m · Office clock")
            final int workedMinutes =
                (attendanceToday['workedMinutes'] as num?)?.toInt() ?? 0;
            final int hours = workedMinutes ~/ 60;
            final int mins = workedMinutes % 60;
            final String workedSummary =
                'Worked ${hours}h ${mins}m · Office clock';

            // Extract HH:mm from ISO string like "2026-12-25T10:40:17.573"
            String formatClockTime(dynamic raw) {
              if (raw == null) return '--:--';
              final dt = DateTime.tryParse(raw.toString());
              if (dt == null) return '--:--';
              final hh = dt.hour.toString().padLeft(2, '0');
              final mm = dt.minute.toString().padLeft(2, '0');
              return '$hh:$mm';
            }

            final String statusLabel =
                (attendanceToday['status'] ??
                        (isCheckedIn ? 'Present' : 'Checked out'))
                    .toString();
            final String checkTimeLabel = formatClockTime(
              isCheckedIn
                  ? attendanceToday['clockIn']
                  : attendanceToday['clockOut'],
            );

            return AttendanceHomeDashboardView(
              userName: (summary['fullName'] ?? 'Not Found').toString(),
              dateLabel: 'TODAY · FRI 25 DEC',
              isCheckedIn: isCheckedIn,
              statusLabel: statusLabel,
              isCheckActionDisabled: canNotDoCheckInOrOut,
              checkTimeLabel: checkTime,
              workedSummary: workedSummary,
              openTasksCount: (summary['openTasks'] as num?)?.toInt() ?? 0,
              leaveCount:
                  (summary['myPendingLeaveRequests'] as num?)?.toInt() ?? 0,
              toApproveCount: (summary['assignedAssets'] as num?)?.toInt() ?? 0,
              chatCount: (summary['unreadChats'] as num?)?.toInt() ?? 0,
              onCheckToggle: () async {
                final coords = await getCurrentLatLng();
                if (coords == null) {
                  Get.snackbar(
                    'Location required',
                    'Enable GPS and permission to continue.',
                  );
                  return;
                }

                final deviceId = await getOrCreateDeviceId();
                final payload = {
                  'latitude': coords.latitude,
                  'longitude': coords.longitude,
                  'deviceId': deviceId,
                  'note': '',
                };

                final endpoint = isCheckedIn
                    ? '/attendance/check-out' // replace with your exact path
                    : '/attendance/check-in'; // replace with your exact path

                try {
                  await Apiconnect.dio.post(endpoint, data: payload);
                  await attendenceController.userSummary();
                  Get.snackbar(
                    'Success',
                    isCheckedIn
                        ? 'Checked out successfully.'
                        : 'Checked in successfully.',
                  );
                } on DioException catch (e) {
                  final msg = e.response?.data is Map
                      ? (e.response?.data['message'] ?? e.message)
                      : e.message;
                  Get.snackbar(
                    'Failed',
                    msg?.toString() ?? 'Could not update attendance.',
                  );
                }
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
class AttendanceHomeDashboardView extends StatefulWidget {
  const AttendanceHomeDashboardView({
    super.key,
    required this.userName,
    required this.dateLabel,
    required this.isCheckedIn,
    required this.statusLabel,
    required this.checkTimeLabel,
    required this.workedSummary,
    this.isCheckActionDisabled = false,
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
  final bool isCheckActionDisabled;
  final String workedSummary;
  final int openTasksCount;
  final int leaveCount;
  final int toApproveCount;
  final int chatCount;
  final Future<void> Function() onCheckToggle;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onOpenTasksTap;
  final VoidCallback? onLeaveTap;
  final VoidCallback? onToApproveTap;
  final VoidCallback? onChatTap;

  @override
  State<AttendanceHomeDashboardView> createState() =>
      _AttendanceHomeDashboardViewState();
}

class _AttendanceHomeDashboardViewState
    extends State<AttendanceHomeDashboardView> {
  bool _isCheckingToggle = false;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _handleCheckToggle() async {
    if (_isCheckingToggle || widget.isCheckActionDisabled) return;
    if (_isCheckingToggle) return;
    setState(() => _isCheckingToggle = true);
    try {
      await widget.onCheckToggle();
    } finally {
      if (mounted) {
        setState(() => _isCheckingToggle = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.pageMuted,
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
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                            letterSpacing: -0.6,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: c.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: c.border),
                    ),
                    child: InkWell(
                      onTap: widget.onNotificationsTap,
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: 54,
                        height: 54,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: c.primary,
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
                  color: c.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.border),
                  boxShadow: [
                    BoxShadow(
                      color: c.text.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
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
                            widget.dateLabel.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: c.textSecondary,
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
                            color: c.successBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            widget.statusLabel,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: c.successText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.isCheckedIn
                          ? 'Checked in · ${widget.checkTimeLabel}'
                          : 'Checked out · ${widget.checkTimeLabel}',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: c.text,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.workedSummary,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed:
                            (_isCheckingToggle || widget.isCheckActionDisabled)
                            ? null
                            : _handleCheckToggle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.isCheckActionDisabled
                              ? c.textMuted
                              : widget.isCheckedIn
                              ? c.dangerText
                              : c.primaryStrong,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: c.surfaceAlt,
                          disabledForegroundColor: c.textSecondary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: _isCheckingToggle
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isCheckActionDisabled
                                    ? 'Disabled'
                                    : widget.isCheckedIn
                                    ? 'Check out'
                                    : 'Check in',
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
                mainAxisExtent: 170,
                children: [
                  _MetricCard(
                    label: 'OPEN TASKS',
                    value: '${widget.openTasksCount}',
                    icon: Icons.format_list_bulleted_rounded,
                    iconColor: c.primary,
                    iconBg: c.primarySoft,
                    onTap: widget.onOpenTasksTap,
                  ),
                  _MetricCard(
                    label: 'PENDING LEAVE REQUESTS',
                    value: '${widget.leaveCount}',
                    icon: Icons.calendar_today_rounded,
                    iconColor: c.warningText,
                    iconBg: c.warningBg,
                    onTap: widget.onLeaveTap,
                  ),
                  _MetricCard(
                    label: 'ASSIGNED ASSETS',
                    value: '${widget.toApproveCount}',
                    icon: Icons.check_rounded,
                    iconColor: c.successText,
                    iconBg: c.successBg,
                    onTap: widget.onToApproveTap,
                  ),
                  // _MetricCard(
                  //   label: 'CHAT',
                  //   value: '${widget.chatCount}',
                  //   icon: Icons.chat_bubble_outline_rounded,
                  //   iconColor: const Color(0xFF7C3AED),
                  //   iconBg: const Color(0xFFF3EEFF),
                  //   onTap: widget.onChatTap,
                  // ),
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
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: c.text.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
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
                  color: isDark
                      ? iconColor.withValues(alpha: 0.16)
                      : iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: isDark
                      ? Color.lerp(iconColor, Colors.white, 0.35)!
                      : iconColor,
                  size: 22,
                ),
              ),
              const Spacer(),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.textSecondary,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: c.text,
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
