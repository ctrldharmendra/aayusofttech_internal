

import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/state_manager.dart';

class forgotPassView extends GetView<Authcontroller> {


  @override
  Widget build(BuildContext context) {
       return Scaffold(
      appBar: AppBar(title: Text("")),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Appsize.screenPaddingHr,
          vertical: Appsize.screenPaddingVr,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

                Column(
                  children: [
              // TENANT CODE 
                    CustomTextField(
                  hintText: "Enter TENANT CODE",
                  labelText: "TENANT CODE",
                  prefixIcon: Icons.abc_rounded,
                  controller: controller.tenantCode,
                ),
              SizedBox(height: Appsize.mVGap),

              // EMAIL
                CustomTextField(
                  hintText: "Enter Your Email",
                  labelText: "Email",
                  prefixIcon: Icons.email,
                  controller: controller.email,
                ),
              SizedBox(height: Appsize.mVGap),

                  ],
                ),

              SizedBox(height: Appsize.mVGap),

              // SHOWING Error RESPONSE TO END USER
              Obx(() {
                if (controller.validationError.value.isEmpty) {
                  return SizedBox.shrink();
                }

                return Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    controller.validationError.value,
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
                );
              }),

              FilledButton(
                onPressed: () async {
                  Loader.show(context);
                  await controller.forgotPassword();
                  Loader.hide();
                },
                child: Text("Proceed"),
              ),
            ],
          ),
        ),
      ),
    );
  }
  }
