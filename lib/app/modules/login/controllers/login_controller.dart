



import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final loginPhoneController = TextEditingController();
  final loginPasswordController = TextEditingController();

  RxBool loginPasswordObscure = true.obs;
  RxBool isLoggingIn = false.obs;

  bool _isValidPhone(String phone) {
    return phone.trim().length >= 10;
  }

  Future<void> login() async {
    final phone = loginPhoneController.text.trim();
    final pass = loginPasswordController.text;

    if (phone.isEmpty || pass.isEmpty) {
      Get.snackbar('Missing info', 'Phone and password are required');
      return;
    }
    if (!_isValidPhone(phone)) {
      Get.snackbar('Invalid phone', 'Please enter a valid phone number');
      return;
    }

    // isLoggingIn.value = true;

    try {
      // TODO: ekhane real API call korba
      await Future.delayed(const Duration(seconds: 1));

      // success hole:
      Get.offAllNamed('/home');
    } catch (e) {
      Get.snackbar('Login failed', 'Please try again');
    } finally {
      isLoggingIn.value = false;
    }
  }

  // @overrideA
  // void onClose() {
  //   loginPhoneController.dispose();
  //   loginPasswordController.dispose();
  //   super.onClose();
  // }
}
