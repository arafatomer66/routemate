import 'package:get/get.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../../../config/network_service.dart';
import '../../../core/constants/api_constants.dart';

class RoutePostController extends GetxController {
  final origin = Rx<LatLng?>(null);
  final originLabel = ''.obs;
  final dest = Rx<LatLng?>(null);
  final destLabel = ''.obs;
  final departAt = Rx<DateTime?>(null);
  final recurrence = 'one_time'.obs;
  final recurrenceDays = <int>{}.obs;
  final seats = 1.obs;
  final vehicleType = 'car'.obs;
  final vehicleId = ''.obs;
  final notes = ''.obs;

  final myVehicles = <Map<String, dynamic>>[].obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  Future<void> loadVehicles() async {
    try {
      final res = await NetworkService.instance.dio.get('/vehicles/mine');
      myVehicles.value = List<Map<String, dynamic>>.from(res.data);
      if (myVehicles.isNotEmpty && vehicleId.value.isEmpty) {
        vehicleId.value = myVehicles.first['id'];
        vehicleType.value = myVehicles.first['type'];
      }
    } catch (_) {}
  }

  Future<bool> submit() async {
    if (origin.value == null || dest.value == null || departAt.value == null) {
      errorMessage.value = 'Pick origin, destination and time first.';
      return false;
    }
    if (vehicleId.value.isEmpty) {
      errorMessage.value = 'Add and verify a vehicle before posting.';
      return false;
    }
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final res = await NetworkService.instance.dio.post(ApiConstants.routes, data: {
        'vehicleId': vehicleId.value,
        'originLat': origin.value!.latitude,
        'originLng': origin.value!.longitude,
        'originLabel': originLabel.value.isEmpty ? 'Origin' : originLabel.value,
        'destLat': dest.value!.latitude,
        'destLng': dest.value!.longitude,
        'destLabel': destLabel.value.isEmpty ? 'Destination' : destLabel.value,
        'departAt': departAt.value!.toUtc().toIso8601String(),
        'recurrence': recurrence.value,
        'recurrenceDays': recurrenceDays.toList(),
        'seatsAvailable': seats.value,
        'vehicleType': vehicleType.value,
        'notes': notes.value.isEmpty ? null : notes.value,
      });
      return res.statusCode == 201;
    } catch (e) {
      errorMessage.value = 'Could not post route. ${_extractMessage(e)}';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  String _extractMessage(Object e) {
    final s = e.toString();
    if (s.contains('outside_pilot_corridor')) {
      return 'This route is outside the pilot area.';
    }
    if (s.contains('verification_required')) {
      return 'Complete verification first.';
    }
    if (s.contains('vehicle_not_approved')) {
      return 'Your vehicle is awaiting approval.';
    }
    return '';
  }
}
