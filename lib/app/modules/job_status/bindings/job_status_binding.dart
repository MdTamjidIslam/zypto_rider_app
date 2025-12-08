import 'package:get/get.dart';

import '../controllers/job_status_controller.dart';

class JobStatusBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobStatusController>(
      () => JobStatusController(),
    );
  }
}
