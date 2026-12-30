import 'package:aayuemployeetracking/controllers/attendence/attendence_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AttendenceView extends StatelessWidget {
  const AttendenceView({super.key});

  @override
  Widget build(BuildContext context) {
    final attendenceController = Get.find<AttendenceController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      attendenceController.attendenceOfOneMonth();
    });

    return const Text("Attendence View");
  }
}
