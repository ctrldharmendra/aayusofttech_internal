

import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/state_manager.dart';

class Changepasswordview extends GetView<Authcontroller> {


  @override
  Widget build(BuildContext context) {
       return Scaffold(
      appBar: AppBar(title: Text("Change Password")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Appsize.screenPaddingHr,
            vertical: Appsize.screenPaddingVr,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                    
                Obx(() {
                  return  Column(
                    children: [
                      Image.asset("assets/images/Reset password.webp"),
                // CURRENT PASSWORD
                      CustomTextField(
                    hintText: "Enter Your Current Password",
                    labelText: "Current Password",
                    prefixIcon: Icons.lock,
                    suffixIcon: IconButton(
                      onPressed: () {
                        controller.togglePassword();
                      },
                      icon: Icon(
                        controller.obsecure.value
                            ? Icons.visibility_off
                            :
                             Icons.visibility,
                      ),
                    ),
                    controller: controller.currentPassword,
                    obsecureText: controller.obsecure.value,
                  ),
                SizedBox(height: Appsize.mVGap),
                    
                // NEW PASSWORD
                    
                  CustomTextField(
                    hintText: "Enter Your New Password",
                    labelText: "New Password",
                    prefixIcon: Icons.lock,
                    suffixIcon: IconButton(
                      onPressed: () {
                        controller.togglePassword();
                      },
                      icon: Icon(
                        controller.obsecure.value
                            ? Icons.visibility_off
                            :
                             Icons.visibility,
                      ),
                    ),
                    controller: controller.newPassword,
                    obsecureText: controller.obsecure.value,
                  ),
                SizedBox(height: Appsize.mVGap),
                    
                      // CONFIRM PASSOWRD 
                  CustomTextField(
                    hintText: "Enter Your New Password Again",
                    labelText: "New Password Again",
                    prefixIcon: Icons.lock,
                    suffixIcon: IconButton(
                      onPressed: () {
                        controller.togglePassword();
                      },
                      icon: Icon(
                        controller.obsecure.value
                            ? Icons.visibility_off
                            :
                             Icons.visibility,
                      ),
                    ),
                    controller: controller.confirmPassword,
                    obsecureText: controller.obsecure.value,
                  ),
                    ],
                  );
                }),
                    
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
                    await controller.changePassword();
                    Loader.hide();
                  },
                  child: Text("Proceed"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  }
