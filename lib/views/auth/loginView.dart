import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/routes/appPages.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class Loginview extends GetView<Authcontroller> {
  const new({super.key});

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
              // EMAIL
              CustomTextField(
                hintText: "Enter Your Email",
                labelText: "Email",
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: controller.email,
              ),

              SizedBox(height: Appsize.mVGap),

              // PASSWORD
              Obx(() {
                return CustomTextField(
                  hintText: "Enter Your Password",
                  labelText: "Password",
                  prefixIcon: Icons.lock,
                  suffixIcon: IconButton(
                    onPressed: () {
                      controller.togglePassword();
                    },
                    icon: Icon(
                      controller.obsecure.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                  controller: controller.password,
                  obsecureText: controller.obsecure.value,
                );
              }),

              SizedBox(height: Appsize.mVGap),

              // TCODE
              CustomTextField(
                hintText: "Enter Your TenantCode",
                labelText: "TenantCode",
                prefixIcon: Icons.verified_user,
                controller: controller.tenantCode,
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
              // LOGIN BUTON
              FilledButton(
                onPressed: () async {
                  Loader.show(context);
                  await controller.login();
                  Loader.hide();
                },
                child: Text("Login"),
              ),

              // FORGOT BUTTON
               TextButton(
                onPressed: () {
                controller.clearValidationError();
                  Get.toNamed(Approutes.forgotPassword);
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text("Forgot password."),
              ),
              // REGISTER BUTOTN
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text("Register Rather."),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
