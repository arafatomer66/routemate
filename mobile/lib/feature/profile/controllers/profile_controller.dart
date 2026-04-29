import 'package:get/get.dart';
import '../../../config/network_service.dart';
import '../../../core/helpers/auth_storage.dart';

class ProfileController extends GetxController {
  final me = Rxn<Map<String, dynamic>>();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final res = await NetworkService.instance.dio.get('/auth/me');
      me.value = Map<String, dynamic>.from(res.data);
    } catch (_) {} finally {
      isLoading.value = false;
    }
  }

  Future<void> updateName(String name) async {
    await NetworkService.instance.dio.patch('/profile/me', data: {'name': name});
    await load();
  }

  Future<void> updateGender(String gender) async {
    await NetworkService.instance.dio.patch('/profile/me', data: {'gender': gender});
    await load();
  }

  Future<void> setFcmToken(String token) async {
    await NetworkService.instance.dio.patch('/profile/me', data: {'fcmToken': token});
  }

  Future<void> blockUser(String userId) async {
    await NetworkService.instance.dio.post('/profile/block', data: {'userId': userId});
  }

  Future<void> reportUser({
    required String userId,
    required String reason,
    String? details,
  }) async {
    await NetworkService.instance.dio.post('/reports', data: {
      'reportedUserId': userId,
      'reason': reason,
      if (details != null) 'details': details,
    });
  }

  Future<void> logout() async {
    await AuthStorage.clear();
    Get.offAllNamed('/phone');
  }
}
