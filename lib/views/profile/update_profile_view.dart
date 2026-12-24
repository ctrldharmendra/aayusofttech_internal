import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/views/home/home.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class UpdateProfile extends GetView<Authcontroller> {
  const UpdateProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final data = Get.arguments;

    controller.fullName.text = data['fullName'];
    controller.email.text = data['email'];
    controller.userName.text = data['userName'];

    return Scaffold(
      appBar: AppBar(title: Text("Update Profile")),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Appsize.screenPaddingHr,
          vertical: Appsize.screenPaddingVr,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // EMAIL
              CustomTextField(
                hintText: "Enter Your Email",
                labelText: "Email",
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: controller.email,
              ),

              SizedBox(height: Appsize.mVGap),

              // USERNAME
              CustomTextField(
                hintText: "Enter Your Username",
                labelText: "Username",
                prefixIcon: Icons.verified_user,
                controller: controller.userName,
              ),

              SizedBox(height: Appsize.mVGap),

              // TCODE
              CustomTextField(
                hintText: "Enter Your Full Name",
                labelText: "Full Name",
                prefixIcon: Icons.abc,
                controller: controller.fullName,
              ),
              SizedBox(height: Appsize.lVGap),

              // SHOWING Error RESPONSE TO END USER
              Obx(() {
                return Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    controller.validationError.value,
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
                );
              }),
              // UPDATE BUTON
              FilledButton(
                onPressed: () async {
                  Loader.show(context);
                  await controller.updateProfile();
                  Loader.hide();
                },
                child: Text("Update"),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
