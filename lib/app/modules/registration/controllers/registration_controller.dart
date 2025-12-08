



import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegisterController extends GetxController {
  final regNameController = TextEditingController();
  final regPhoneController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();

  RxBool regPasswordObscure = true.obs;
  RxBool regConfirmPasswordObscure = true.obs;
  RxBool isRegistering = false.obs;

  bool _isValidPhone(String phone) {
    return phone.trim().length >= 10;
  }

  Future<void> register() async {
    final name = regNameController.text.trim();
    final phone = regPhoneController.text.trim();
    final pass = regPasswordController.text;
    final cPass = regConfirmPasswordController.text;

    if (name.isEmpty || phone.isEmpty || pass.isEmpty || cPass.isEmpty) {
      Get.snackbar('Missing info', 'All fields are required');
      return;
    }

    if (!_isValidPhone(phone)) {
      Get.snackbar('Invalid phone', 'Please enter a valid phone number');
      return;
    }

    if (pass.length < 6) {
      Get.snackbar('Weak password', 'Password must be at least 6 characters');
      return;
    }

    if (pass != cPass) {
      Get.snackbar('Password mismatch', 'Passwords do not match');
      return;
    }

    isRegistering.value = true;

    try {
      // TODO: ekhane real API call korba
      await Future.delayed(const Duration(seconds: 1));

      Get.snackbar('Registration successful', 'Please login to continue');
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Registration failed', 'Please try again');
    } finally {
      isRegistering.value = false;
    }
  }

  // @override
  // void onClose() {
  //   regNameController.dispose();
  //   regPhoneController.dispose();
  //   regPasswordController.dispose();
  //   regConfirmPasswordController.dispose();
  //   super.onClose();
  // }
}
