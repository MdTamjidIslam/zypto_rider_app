



import 'package:get/get.dart';

class SplashPageController extends GetxController {

  @override
  void onReady() {
    super.onReady();

    // 2.5 sec splash dekhate chaile
    Future.delayed(Duration(seconds: 2), () {
      goNext();
    });

    // jodi instantly next page e jete chao, tahole:
    // Future.microtask(() => goNext());
  }

  void goNext() {
    // ekhane tumi login / verification check o korte parba
    Get.offAllNamed('/login'); // route name correct thakte hobe
  }
}