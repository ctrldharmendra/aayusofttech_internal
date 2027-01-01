import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/controllers/leave/leave_controller.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/views/leave/create_leave_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LeaveView extends StatefulWidget {
  const LeaveView({super.key});

  @override
  State<LeaveView> createState() => _LeaveViewState();
}

class _LeaveViewState extends State<LeaveView> {
  final LeaveController leaveController = Get.find<LeaveController>();
  final Authcontroller authController = Get.find<Authcontroller>();

  String _formatDate(dynamic raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw.toString());
    if (dt == null) return raw.toString();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  Color _statusColor(String status, AppPalette c) {
    switch (status) {
      case 'Approved':
        return c.successText;
      case 'Rejected':
        return c.dangerText;
      case 'Cancelled':
        return c.textMuted;
      default:
        return c.warningText;
    }
  }

  Color _statusBg(String status, AppPalette c) {
    switch (status) {
      case 'Approved':
        return c.successBg;
      case 'Rejected':
        return c.dangerBg;
      case 'Cancelled':
        return c.surfaceAlt;
      default:
        return c.warningBg;
    }
  }

  bool _canCancel(Map request) {
    final status = (request['status'] ?? '').toString();
    if (status != 'Pending') return false;
    final currentUserId = authController.currentUser.value?.data?.userId;
    final requestUserId = request['userId']?.toString();
    if (currentUserId == null || requestUserId == null) return false;
    return currentUserId == requestUserId;
  }

  List<String> _filterItems() {
    final items = <String>['All'];
    final data = leaveController.leaveStatuses.data;
    if (data is List) {
      for (final s in data) {
        if (s is Map && s['value'] != null) {
          items.add(s['value'].toString());
        }
      }
    }
    // de-dupe preserving order
    final seen = <String>{};
    return items.where((e) => seen.add(e)).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      leaveController.getLeaveStatuses();
      leaveController.getLeaveRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final permissions = authController.currentUser.value?.data?.permissions ?? [];
    final hasAccess = permissions.any(
      (p) => p.toLowerCase() == 'leave.apply',
    );

    if (!hasAccess) {
      return Scaffold(
        backgroundColor: c.background,
        body: const Center(
          child: Text('Leave access requires Leave.Apply permission.'),
        ),
      );
    }

    return GetBuilder<LeaveController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: c.background,
          body: Column(
            children: [
              Obx(() {
                final items = _filterItems();
                final selected = controller.selectedStatusFilter.value;
                final safeSelected = items.contains(selected) ? selected : 'All';
                return SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: Appsize.globalMainPadding,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final status = items[index];
                      final isSelected = safeSelected == status;
                      return GestureDetector(
                        onTap: () {
                          controller.selectedStatusFilter.value = status;
                          controller.getLeaveRequests(status: status);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isSelected ? c.primaryStrong : c.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? c.primaryStrong : c.border,
                            ),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : c.text,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
              const SizedBox(height: 10),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final List requests = controller.leaveRequests.data is List
                      ? controller.leaveRequests.data
                      : [];

                  if (requests.isEmpty) {
                    return const Center(child: Text('No leave requests found'));
                  }

                  return RefreshIndicator(
                    onRefresh: () => controller.getLeaveRequests(),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(Appsize.globalMainPadding),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index] is Map
                            ? Map<String, dynamic>.from(requests[index])
                            : <String, dynamic>{};
                        final status = (req['status'] ?? '').toString();
                        final type = (req['leaveTypeName'] ?? '').toString();
                        final from = _formatDate(req['fromDate']);
                        final to = _formatDate(req['toDate']);
                        final days = req['days'];
                        final session = (req['session'] ?? '').toString();
                        final reason = (req['reason'] ?? '').toString();
                        final reviewedBy = req['reviewedByName'];
                        final reviewedAt = req['reviewedAt'];
                        final remark = req['reviewRemark'];

                        return Card(
                          color: c.surface,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: c.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        type.isEmpty ? 'Leave' : type,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: c.text,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _statusBg(status, c),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _statusColor(status, c),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$from  →  $to',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Days: ${days ?? '-'}  ·  Session: $session',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                                if (reason.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    reason,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: c.text,
                                    ),
                                  ),
                                ],
                                if (status == 'Rejected' &&
                                    remark != null &&
                                    remark.toString().isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Remark: $remark',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.dangerText,
                                    ),
                                  ),
                                ],
                                if (reviewedBy != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Reviewed by: $reviewedBy'
                                    '${reviewedAt != null ? '  ·  ${_formatDate(reviewedAt)}' : ''}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                                if (_canCancel(req)) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: () async {
                                        final ok = await leaveController
                                            .cancelLeave(
                                          req['id']?.toString() ?? '',
                                        );
                                        if (ok) {
                                          Get.snackbar(
                                            'Success',
                                            'Leave cancelled',
                                            backgroundColor:
                                                Colors.green.shade100,
                                            colorText: Colors.green.shade900,
                                          );
                                        }
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: c.dangerText,
                                        side: BorderSide(color: c.dangerBg),
                                      ),
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'leave_fab',
            onPressed: () {
              Get.to(() => CreateLeaveView());
            },
            backgroundColor: c.primaryStrong,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}