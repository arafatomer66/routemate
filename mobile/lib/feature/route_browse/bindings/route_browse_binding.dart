import 'package:get/get.dart';
import '../controllers/route_browse_controller.dart';

class RouteBrowseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RouteBrowseController(), fenix: true);
  }
}
