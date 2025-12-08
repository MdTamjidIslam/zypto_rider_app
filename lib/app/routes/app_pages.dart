import 'package:get/get.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/job_detail/bindings/job_detail_binding.dart';
import '../modules/job_detail/views/job_detail_view.dart';
import '../modules/job_health/bindings/job_health_binding.dart';
import '../modules/job_health/views/job_health_view.dart';
import '../modules/job_status/bindings/job_status_binding.dart';
import '../modules/job_status/views/job_status_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/registration/bindings/registration_binding.dart';
import '../modules/registration/views/registration_view.dart';
import '../modules/rider_earning/bindings/rider_earning_binding.dart';
import '../modules/rider_earning/views/rider_earning_view.dart';
import '../modules/rider_profile/bindings/rider_profile_binding.dart';
import '../modules/rider_profile/views/rider_profile_view.dart';
import '../modules/rider_verification/bindings/rider_verification_binding.dart';
import '../modules/rider_verification/views/rider_verification_view.dart';
import '../modules/splash_page/bindings/splash_page_binding.dart';
import '../modules/splash_page/views/splash_page_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH_PAGE;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.JOB_DETAIL,
      page: () => const JobDetailView(),
      binding: JobDetailBinding(),
    ),
    GetPage(
      name: _Paths.RIDER_PROFILE,
      page: () => const RiderProfileView(),
      binding: RiderProfileBinding(),
    ),
    GetPage(
      name: _Paths.RIDER_EARNING,
      page: () => const RiderEarningView(),
      binding: RiderEarningBinding(),
    ),
    GetPage(
      name: _Paths.RIDER_VERIFICATION,
      page: () => const RiderVerificationView(),
      binding: RiderVerificationBinding(),
    ),
    GetPage(
      name: _Paths.JOB_STATUS,
      page: () => const JobStatusView(),
      binding: JobStatusBinding(),
    ),
    GetPage(
      name: _Paths.JOB_HEALTH,
      page: () => const JobHealthView(),
      binding: JobHealthBinding(),
    ),
    GetPage(
      name: _Paths.SPLASH_PAGE,
      page: () => const SplashPageView(),
      binding: SplashPageBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTRATION,
      page: () => const RegisterView(),
      binding: RegistrationBinding(),
    ),
  ];
}
