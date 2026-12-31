import 'package:aayuemployeetracking/controllers/attendence/attendence_controller.dart';
import 'package:aayuemployeetracking/services/attendence/attendence_services.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/widgets/skeletons/dashboard_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AttendenceView extends StatefulWidget {
  const AttendenceView({super.key});

  @override
  State<AttendenceView> createState() => _AttendenceViewState();
}

class _AttendenceViewState extends State<AttendenceView> {
  final attendenceController = Get.find<AttendenceController>();

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      attendenceController.attendenceOfOneMonth();
    });
  }

  String _formatDate(DateTime dt) =>
      '${_weekdays[dt.weekday - 1]}, ${dt.day} ${_months[dt.month - 1]} ${dt.year}';

  String _formatDuration(int minutes) {
    if (minutes <= 0) return '--';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Obx(() {
        final rawData = attendenceController.attendenceOfUser.value?.data;

        final List attendanceList;
        if (rawData is List) {
          attendanceList = rawData;
        } else if (rawData is Map) {
          attendanceList = rawData['attendance'] as List? ?? [];
        } else {
          attendanceList = [];
        }

        final totalMinutes = attendanceList.fold<int>(
          0,
          (sum, item) => sum + ((item['workedMinutes'] as num?)?.toInt() ?? 0),
        );

        return Column(
          children: [
            // Header + Range Dropdown
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Attendance Log',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textOnBright,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${attendanceList.length} days · ${_formatDuration(totalMinutes)} worked',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildRangeDropdown(),
                ],
              ),
            ),

            // Body
            Expanded(
              child: attendenceController.isLoading.value
                  ? const DashboardSkeleton()
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () =>
                          attendenceController.attendenceOfOneMonth(),
                      child: attendanceList.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 140),
                                Icon(
                                  Icons.event_busy_rounded,
                                  size: 48,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'No attendance records found',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textOnBright,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Center(
                                  child: Text(
                                    'Try switching the filter or pull down to refresh',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: attendanceList.length,
                              itemBuilder: (context, index) {
                                final item = attendanceList[index];
                                return _buildAttendanceCard(context, item);
                              },
                            ),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildRangeDropdown() {
    final current = attendenceController.selectedRange.value;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.bgMidBright,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<AttendanceRange>(
          value: current,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textOnBright,
            size: 20,
          ),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textOnBright,
          ),
          items: const [
            DropdownMenuItem(
              value: AttendanceRange.week,
              child: Text('This Week'),
            ),
            DropdownMenuItem(
              value: AttendanceRange.month,
              child: Text('This Month'),
            ),
          ],
          onChanged: (value) {
            if (value == null || value == current) return;
            attendenceController.attendenceOfOneMonth(range: value);
          },
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(BuildContext context, dynamic item) {
    final date = DateTime.tryParse(item['date']?.toString() ?? '');
    final clockIn = item['clockIn'] != null
        ? DateTime.tryParse(item['clockIn'].toString())
        : null;
    final clockOut = item['clockOut'] != null
        ? DateTime.tryParse(item['clockOut'].toString())
        : null;

    final status = (item['status'] ?? 'Unknown').toString();
    final workedMinutes = (item['workedMinutes'] as num?)?.toInt() ?? 0;

    // CHECK IF CLOCKOUT HAS DONE OR NOT EXCEPT TODAY
    final now = DateTime.now();
    final isToday =
        clockIn != null &&
        clockIn.year == now.year &&
        clockIn.month == now.month &&
        clockIn.day == now.day;

    final isActive = clockIn != null && clockOut == null && isToday;
    final isMissedCheckout = clockOut == null && !isToday;
    // // CHECK IF CLOCKOUT HAS DONE OR NOT EXCEPT TODAY  END

    final Color badgeColor;
    final Color badgeBg;
    if (isActive) {
      badgeColor = AppColors.primary;
      badgeBg = AppColors.primary.withValues(alpha: 0.12);
    } else if (isMissedCheckout) {
      badgeColor = AppColors.danger;
      badgeBg = AppColors.dangerBg;
    } else if (status.toLowerCase() == 'late') {
      badgeColor = AppColors.danger;
      badgeBg = AppColors.dangerBg;
    } else {
      badgeColor = AppColors.success;
      badgeBg = AppColors.successBg;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgMidBright,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isActive
                      ? Icons.timelapse_rounded
                      : Icons.calendar_today_rounded,
                  size: 18,
                  color: badgeColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  date != null ? _formatDate(date) : '--',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOnBright,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isActive ? 'Running' : status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: Color(0xFFEEEEEE)),
          Row(
            children: [
              Expanded(
                child: _attendanceInfo(
                  Icons.login_rounded,
                  'Clock In',
                  clockIn != null
                      ? TimeOfDay.fromDateTime(clockIn).format(context)
                      : '--:--',
                  AppColors.success,
                ),
              ),
              Expanded(
                child: Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            size: 13,
                            color: isActive
                                ? AppColors.primary
                                : AppColors.danger,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Clock Out',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        clockOut != null
                            ? TimeOfDay.fromDateTime(clockOut).format(context)
                            : isToday
                            ? 'Running'
                            : 'You Missed Checkout',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isMissedCheckout ? 8 : 14,
                          fontWeight: FontWeight.w700,
                          color: isMissedCheckout
                              ? AppColors.danger
                              : AppColors.textOnBright,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _attendanceInfo(
                  Icons.schedule_rounded,
                  'Worked',
                  _formatDuration(workedMinutes),
                  AppColors.textOnBright,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _attendanceInfo(
    IconData icon,
    String title,
    String value,
    Color iconColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnBright,
          ),
        ),
      ],
    );
  }
}
