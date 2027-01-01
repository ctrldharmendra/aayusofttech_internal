import 'package:aayuemployeetracking/controllers/leave/leave_controller.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/widgets/dateInput/CustomDateField.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateLeaveView extends StatefulWidget {
  const CreateLeaveView({super.key});

  @override
  State<CreateLeaveView> createState() => _CreateLeaveViewState();
}

class _CreateLeaveViewState extends State<CreateLeaveView> {
  final LeaveController leaveController = Get.find<LeaveController>();

  List _types() {
    final data = leaveController.leaveTypes.data;
    if (data is List) return data;
    return const [];
  }

  bool _isHalf(String session) {
    return session == 'FirstHalf' || session == 'SecondHalf';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (leaveController.leaveTypes.data == null) {
        leaveController.getLeaveTypes();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Apply Leave',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        final types = _types();
        final typeItems = types
            .map((t) => (t is Map ? t['id']?.toString() : null))
            .whereType<String>()
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leave type
              DropdownButtonFormField<String>(
                value: leaveController.selectedLeaveTypeId.value,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Leave Type',
                  filled: true,
                  fillColor: c.surfaceAlt,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
                items: typeItems
                    .map((id) {
                      final t = types.cast<dynamic>().firstWhere(
                            (e) => e is Map && e['id']?.toString() == id,
                            orElse: () => null,
                          );
                      final name = t is Map ? (t['name']?.toString() ?? id) : id;
                      return DropdownMenuItem<String>(
                        value: id,
                        child: Text(name),
                      );
                    })
                    .toList(),
                onChanged: (value) {
                  leaveController.selectedLeaveTypeId.value = value;
                },
              ),
              const SizedBox(height: 14),

              // From date
              CustomDateField(
                labelText: 'From Date',
                hintText: 'mm/dd/yyyy',
                value: leaveController.fromDate.value,
                onChanged: (date) {
                  leaveController.fromDate.value = date;
                  if (_isHalf(leaveController.session.value)) {
                    leaveController.toDate.value = date;
                  }
                },
              ),
              const SizedBox(height: 14),

              // To date
              CustomDateField(
                labelText: 'To Date',
                hintText: 'mm/dd/yyyy',
                value: leaveController.toDate.value,
                onChanged: (date) {
                  if (_isHalf(leaveController.session.value)) return;
                  leaveController.toDate.value = date;
                },
              ),
              const SizedBox(height: 14),

              // Session
              DropdownButtonFormField<String>(
                value: leaveController.session.value,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Session',
                  filled: true,
                  fillColor: c.surfaceAlt,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
                items: const ['Full', 'FirstHalf', 'SecondHalf']
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s,
                        child: Text(s),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  leaveController.session.value = value;
                  if (_isHalf(value) && leaveController.fromDate.value != null) {
                    leaveController.toDate.value = leaveController.fromDate.value;
                  }
                },
              ),
              const SizedBox(height: 14),

              // Reason
              // CustomTextField(
              //   labelText: 'Reason',
              //   hintText: 'Enter reason',
              //   controller: leaveController.reasonController,
              // ),



                         TextFormField(
                controller: leaveController.reasonController,
                maxLines: 4,
                decoration: _inputDecoration(hintText: 'Enter Reason'),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textOnBright,
                ),
              ),

              const SizedBox(height: 22),
              Row(
              mainAxisAlignment: MainAxisAlignment.end,
                children: [

                  OutlinedButton(
                    onPressed: () => Navigator.maybePop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.text,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),

                  ElevatedButton.icon(
                    onPressed: leaveController.isLoading.value
                        ? null
                        : () async {
                            final ok = await leaveController.applyLeave();
                            if (ok) {
                              Get.snackbar(
                                'Success',
                                'Leave applied successfully',
                                backgroundColor: Colors.green.shade100,
                                colorText: Colors.green.shade900,
                              );
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            }
                          },
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text('Apply'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.primaryStrong,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}





  InputDecoration _inputDecoration({
    String? hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.bgMidBright,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide:  BorderSide(color: AppColors.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );
  }

