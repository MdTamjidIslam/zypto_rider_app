import 'package:get/get.dart';

class RiderProfileController extends GetxController {


  RxBool isOnline = true.obs;

  void toggleOnline(bool value) {
    isOnline.value = value;

    // TODO: ekhane tumi API call dite paro
    // updateOnlineStatusOnServer(value);
  }






  //TODO: Implement RiderProfileController

  final count = 0.obs;
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  void increment() => count.value++;
}
