import 'package:get/get.dart';
import '../controllers/route_post_controller.dart';

class RoutePostBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RoutePostController(), fenix: true);
  }
}
