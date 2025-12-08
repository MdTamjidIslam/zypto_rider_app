import 'package:get/get.dart';

import '../controllers/rider_earning_controller.dart';

class RiderEarningBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderEarningController>(
      () => RiderEarningController(),
    );
  }
}
