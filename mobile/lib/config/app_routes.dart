import 'package:get/get.dart';
import '../feature/auth/views/phone_screen.dart';
import '../feature/auth/views/otp_screen.dart';
import '../feature/auth/bindings/auth_binding.dart';
import '../feature/route_post/views/post_route_screen.dart';
import '../feature/route_post/bindings/route_post_binding.dart';
import '../feature/verification/views/verification_screen.dart';
import '../feature/shell/main_shell.dart';

class Routes {
  static const phone = '/phone';
  static const otp = '/otp';
  static const home = '/home';
  static const postRoute = '/post-route';
  static const verification = '/verification';
  static const profile = '/profile';
}

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: Routes.phone,
      page: () => const PhoneScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.otp,
      page: () => const OtpScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const MainShell(),
    ),
    GetPage(
      name: Routes.postRoute,
      page: () => const PostRouteScreen(),
      binding: RoutePostBinding(),
    ),
    GetPage(
      name: Routes.verification,
      page: () => const VerificationScreen(),
    ),
  ];
}
