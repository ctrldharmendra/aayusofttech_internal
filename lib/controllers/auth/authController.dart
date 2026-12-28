import 'package:aayuemployeetracking/services/device_registration/device_registration_service.dart';
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/layouts/main_layout.dart';
import 'package:aayuemployeetracking/models/auth/authModel.dart';
import 'package:aayuemployeetracking/models/auth/loginModel.dart';
import 'package:aayuemployeetracking/services/auth/authService.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/views/home/home.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Authcontroller extends GetxController {
  var isLoading = false.obs;
  final RxString validationError = ''.obs;

  final currentUser =
      Rxn<AuthMeModel>(); // Holds the /auth/me response reactively

  var loginUser = LoginModel(
    success: false,
    data: null,
    message: null,
    correlationId: null,
  );

  //  Login VARIABLE
  var email = TextEditingController(text: 'dharmendrathakur.dev@gmail.com');
  var password = TextEditingController(text: 'dharmendra');
  var tenantCode = TextEditingController(text: 'PLATFORM');
  var obsecure = true.obs;
  //  Login VARIABLE ENDs

  // LOGIN
  Future login() async {
    final emailText = email.text.trim();
    final passwordText = password.text;
    final tenantText = tenantCode.text.trim();

    if (emailText.isEmpty || passwordText.isEmpty || tenantText.isEmpty) {
      Get.snackbar(
        'Missing Fields',
        'Please enter your tenant code, email, and password.',
        colorText: AppColors.danger,
        backgroundColor: AppColors.dangerBg,
        animationDuration: const Duration(milliseconds: 10),
        duration: const Duration(seconds: 5),
      );
      return;
    }

    try {
      isLoading(true);
      validationError.value = "";

      var response = await Authservice.login(
        emailText,
        passwordText,
        tenantText,
      );

      // if login success then show succes toast
      if (response.data['success']) {
        loginUser = LoginModel.fromJson(response.data);

        // save tokens
        var storageController = Get.find<Storagecontroller>();
        storageController.saveLoginToken(
          accessToken: loginUser.data!.accessToken!,
          refreshToken: loginUser.data!.refreshToken!,
        );

        DeviceRegistrationService.registerCurrentDevice();
        DeviceRegistrationService.listenToTokenRefresh();

        // Load the profile and permissions before the chat starts.
        await authMe();

        Get.snackbar(
          "Success!",
          response.data['message'],
          backgroundColor: AppColors.successBg,
          colorText: AppColors.success,
          animationDuration: const Duration(milliseconds: 10),
          duration: const Duration(seconds: 5),
        );

        // Get.offAll(() => Home());
        Get.offAll(() => const MainLayout());
      }
    } on DioException catch (e) {
      isLoading.value = false;
      // print("ERROR RESPONSE: ${e}");
      // print("STATUS CODE: ${e.response?.statusCode}");

      // if response code is 401 then show invalid credentials
      if (e.response?.statusCode == 401) {
        validationError.value = 'Incorrect Credentials.';
      } else {
        validationError.value = e.message ?? "Something went wrong.";
      }
    } finally {
      isLoading.value = false;
      // print("3. Login completed");
    }
  }

  // AUTH ME
  Future authMe() async {
    try {
      isLoading.value = true;
      var response = await Authservice.authMe();

      if (response.data['success'] == true) {
        isLoading.value = false;
        currentUser.value = AuthMeModel.fromJson(response.data);
      }

      //  print("${response}, RESPONSEEE");
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        debugPrint('STATUS: ${e.response?.statusCode}'); //401
        // print(Authinterceptorcontroller.isAccessTokenExpired.value);
      }
      // debugPrint('DATA: ${e.response?.data}');
      // debugPrint('MESSAGE: ${e.message}');
      return;
    }
  }

  // CHANGE PASSWORD
  var currentPassword = TextEditingController(text: "Dharmendra");
  var newPassword = TextEditingController(text: "Dharmendra");
  var confirmPassword = TextEditingController(text: "Dharmendra");
  Future changePassword() async {
    final currentPasswordText = currentPassword.text.trim();
    final newPasswordText = newPassword.text.trim();
    final confirmPasswordText = confirmPassword.text.trim();

    if (confirmPasswordText != newPasswordText) {
      validationError.value = "New Passwod and Confirm did not Match.";
      return;
    }
    try {
      isLoading.value = true;
      validationError.value = "";
      var response = await Authservice.changePassword(
        currentPasswordText,
        newPasswordText,
      );

      if (response.data['success']) {
        Get.snackbar(
          "Success!",
          response.data['message'],
          backgroundColor: AppColors.successBg,
          colorText: AppColors.success,
          animationDuration: const Duration(milliseconds: 10),
          duration: const Duration(seconds: 5),
        );
        return;
      } else {
        validationError.value =
            response?.data?['title'] ??
            response?.data?['detail'] ??
            "Somthing went wrong!";
      }
    } on DioException catch (e) {
      validationError.value = e.response?.data?['detail'] ?? "Something Wrong";
      isLoading.value = false;
    } finally {
      isLoading.value = false;
    }
  }
  // CHANGE PASSWORD END

  // FORGOT PASSWORD
  Future forgotPassword() async {
    final tenantText = tenantCode.text.trim();
    final emailText = email.text.trim();

    if (tenantText.isEmpty || emailText.isEmpty) {
      validationError.value = "Required these fields.";
      return;
    }
    try {
      isLoading.value = true;
      validationError.value = "";
      var response = await Authservice.forgotPassword(tenantText, emailText);
      if (response.data['success']) {
        Get.snackbar(
          "Success!",
          response.data['data']['message'] ?? "Success",
          backgroundColor: AppColors.successBg,
          colorText: AppColors.success,
          animationDuration: const Duration(milliseconds: 10),
          duration: const Duration(seconds: 5),
        );
        return;
      } else {
        validationError.value =
            response?.data?['data']?.message ??
            response?.data?['message'] ??
            "Something Went Wrong!";
      }
    } on DioException catch (e) {
      validationError.value =
          e.response?.data?['data']?.message ??
          e.response?.data?['message'] ??
          "Something Went Wrong!";

      isLoading.value = false;
    } finally {
      isLoading.value = false;
    }
  }
  // FORGOT PASSWORD END

  // UPDATE PROFILE
  var userName = TextEditingController(text: 'dharmendra');
  var fullName = TextEditingController(text: 'PLATFORM');
  Future updateProfile() async {
    try {
      final emailText = email.text.trim();
      final userNameText = userName.text;
      final fullNameText = fullName.text.trim();

      if (emailText.isEmpty || fullNameText.isEmpty || userNameText.isEmpty) {
        Get.snackbar(
          'Missing Fields',
          'All Fields are required',
          colorText: AppColors.danger,
          backgroundColor: AppColors.dangerBg,
          animationDuration: const Duration(milliseconds: 10),
          duration: const Duration(seconds: 5),
        );
        return;
      }

      isLoading.value = true;
      validationError.value = "";
      var response = await Authservice.updateProfile(
        emailText,
        userNameText,
        fullNameText,
      );

      if (response.data['success'] == true) {
        Get.snackbar(
          "Success!",
          response.data['message'] ?? "Profile updated successfully",
          backgroundColor: AppColors.successBg,
          colorText: AppColors.success,
        );
        Get.offAll(() => Home());
      }
      return;
    } on DioException catch (e) {
      isLoading.value = false;
      validationError.value = e.message ?? "Something went wrong.";
    } finally {
      isLoading.value = false;
    }
  }
  // UPDATE PROFILE ENDS

  // MISCELLANEOUS FUNCTIONS
  // Toggle Passowrd Obsecure
  void togglePassword() {
    obsecure.value = !obsecure.value;
  }

  // clear validation erorr
  void clearValidationError() {
    validationError.value = "";
  }
}
