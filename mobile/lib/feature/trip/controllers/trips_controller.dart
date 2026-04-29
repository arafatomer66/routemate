import 'package:get/get.dart';
import '../../../config/network_service.dart';

class TripsController extends GetxController {
  final trips = <Map<String, dynamic>>[].obs;
  final requests = <Map<String, dynamic>>[].obs;
  final inbox = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        NetworkService.instance.dio.get('/trips/mine'),
        NetworkService.instance.dio.get('/ride-requests/mine'),
        NetworkService.instance.dio.get('/ride-requests/inbox'),
      ]);
      trips.value = List<Map<String, dynamic>>.from(results[0].data);
      requests.value = List<Map<String, dynamic>>.from(results[1].data);
      inbox.value = List<Map<String, dynamic>>.from(results[2].data);
    } catch (_) {} finally {
      isLoading.value = false;
    }
  }

  Future<void> decide(String requestId, String action) async {
    await NetworkService.instance.dio.post(
      '/ride-requests/$requestId/decide',
      data: {'action': action},
    );
    await refreshAll();
  }

  Future<void> cancelRequest(String id) async {
    await NetworkService.instance.dio.post('/ride-requests/$id/cancel');
    await refreshAll();
  }

  Future<void> startTrip(String id) async {
    await NetworkService.instance.dio.post('/trips/$id/start');
    await refreshAll();
  }

  Future<void> completeTrip(String id) async {
    await NetworkService.instance.dio.post('/trips/$id/complete');
    await refreshAll();
  }

  Future<void> cancelTrip(String id) async {
    await NetworkService.instance.dio.post('/trips/$id/cancel');
    await refreshAll();
  }

  Future<void> rate(String tripId, int stars, String? comment) async {
    await NetworkService.instance.dio.post('/ratings', data: {
      'tripId': tripId,
      'stars': stars,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    });
  }
}
