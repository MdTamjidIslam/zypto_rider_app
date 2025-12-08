import 'package:get/get.dart';

import '../controllers/rider_verification_controller.dart';

class RiderVerificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderVerificationController>(
      () => RiderVerificationController(),
    );
  }
}
