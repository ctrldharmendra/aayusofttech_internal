import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/textField/customTextField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_loader/flutter_overlay_loader.dart';
import 'package:get/get.dart';

class Loginview extends GetView<Authcontroller> {
  const Loginview({super.key});

  static const Color _brandPurple = Color(0xFF6328D6);
  static const Color _brandPurpleDark = Color(0xFF33147A);
  static const Color _fieldBorder = Color(0xFFDAD4E6);
  static const Color _mutedIconText = Color(0xFF6F6A7A);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Appsize.screenPaddingHr,
            vertical: Appsize.screenPaddingVr,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.vertical -
                  (Appsize.screenPaddingVr * 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO
                Image.asset('assets/logo.webp', height: 76, fit: BoxFit.contain),
                const SizedBox(height: 12),

                // BRAND TITLE
                const Text(
                  'AayuDesk',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: _brandPurpleDark,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 36),

                // EMAIL
                _StyledLoginField(
                  controller: controller.email,
                  hintText: 'Your email',
                  labelText: 'Email',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: Appsize.mVGap),

                // PASSWORD
                Obx(() {
                  return _StyledLoginField(
                    controller: controller.password,
                    hintText: 'Your password',
                    labelText: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: controller.obsecure.value,
                    suffixIcon: IconButton(
                      onPressed: controller.togglePassword,
                      icon: Icon(
                        controller.obsecure.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _mutedIconText,
                      ),
                    ),
                  );
                }),
                SizedBox(height: Appsize.mVGap),

                // TENANT CODE (with right-aligned label/value matching the mock)
                // _StyledLoginField(
                //   controller: controller.tenantCode,
                //   hintText: 'Tenant code',
                //   prefixIcon: Icons.apartment_rounded,
                //   trailingTag: 'PLATFORM',
                // ),

                // VALIDATION ERROR
                Obx(() {
                  final error = controller.validationError.value;
                  if (error.isEmpty) return const SizedBox(height: 20);
                  return Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        error,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }),

                // LOGIN BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: () async {
                      Loader.show(context);
                      await controller.login();
                      Loader.hide();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _brandPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Login'),
                  ),
                ),
                const SizedBox(height: 22),

                // FORGOT & REGISTER ROW
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        controller.clearValidationError();
                        Get.toNamed(Approutes.forgotPassword);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: _brandPurple,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: const Text('Forgot password'),
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        foregroundColor: _brandPurple,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      child: const Text('Register'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StyledLoginField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? trailingTag;
  final String? labelText;

  const _StyledLoginField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.labelText,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.trailingTag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Loginview._fieldBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: controller,
              hintText: hintText,
              labelText: labelText ?? '',
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              keyboardType: keyboardType,
              obsecureText: obscureText,
            ),
          ),
          if (trailingTag != null)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Text(
                trailingTag!,
                style: const TextStyle(
                  color: Loginview._mutedIconText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
