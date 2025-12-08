

import 'package:get/get.dart';

class RiderEarningController extends GetxController {
  /// Total earning (server theke asbe)
  RxDouble totalEarning = 32540.0.obs;

  /// Total withdrawn (server theke asbe)
  RxDouble totalWithdraw = 21000.0.obs;

  /// Available balance = totalEarning - totalWithdraw
  double get availableBalance => totalEarning.value - totalWithdraw.value;

  /// Simple withdraw handler (demo)
  void requestWithdraw(double amount) {
    if (amount <= 0) {
      Get.snackbar('Invalid amount', 'Please enter a valid amount');
      return;
    }

    if (amount > availableBalance) {
      Get.snackbar(
        'Not enough balance',
        'You can withdraw up to ৳${availableBalance.toStringAsFixed(0)}',
      );
      return;
    }

    // locally update state (demo)
    totalWithdraw.value += amount;

    // TODO: ekhane tumi API call korba
    // await apiWithdraw(amount);

    Get.snackbar(
      'Withdraw request sent',
      'You requested ৳${amount.toStringAsFixed(0)}',
    );
  }
}
