import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../../config/network_service.dart';
import '../../../core/constants/api_constants.dart';

class RouteBrowseController extends GetxController {
  final routes = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final myLat = 23.7460.obs;
  final myLng = 90.3760.obs;
  final radiusKm = 5.0.obs;
  final vehicleFilter = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    refreshLocation();
  }

  Future<void> refreshLocation() async {
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      myLat.value = pos.latitude;
      myLng.value = pos.longitude;
    } catch (_) {}
    await fetchNearby();
  }

  Future<void> fetchNearby() async {
    isLoading.value = true;
    try {
      final res = await NetworkService.instance.dio.get(
        ApiConstants.routesNearby,
        queryParameters: {
          'lat': myLat.value,
          'lng': myLng.value,
          'radiusKm': radiusKm.value,
          if (vehicleFilter.value != null) 'vehicleType': vehicleFilter.value,
        },
      );
      routes.value = List<Map<String, dynamic>>.from(res.data);
    } catch (_) {
      routes.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
