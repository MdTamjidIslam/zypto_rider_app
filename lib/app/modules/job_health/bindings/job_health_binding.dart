import 'package:get/get.dart';

import '../controllers/job_health_controller.dart';

class JobHealthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobHealthController>(
      () => JobHealthController(),
    );
  }
}
