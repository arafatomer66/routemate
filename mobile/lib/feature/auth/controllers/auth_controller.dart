import 'package:get/get.dart';
import '../../../config/network_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/helpers/auth_storage.dart';
import '../../../config/app_routes.dart';

class AuthController extends GetxController {
  final phone = ''.obs;
  final otp = ''.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  Future<void> requestOtp(String phoneNumber) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await NetworkService.instance.dio.post(
        ApiConstants.otpRequest,
        data: {'phone': phoneNumber},
      );
      if (res.statusCode == 200) {
        phone.value = phoneNumber;
        Get.toNamed(Routes.otp);
      }
    } catch (e) {
      errorMessage.value = 'Failed to send OTP. Try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String code) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await NetworkService.instance.dio.post(
        ApiConstants.otpVerify,
        data: {'phone': phone.value, 'code': code},
      );
      if (res.statusCode == 200) {
        final data = res.data as Map<String, dynamic>;
        await AuthStorage.save(
          token: data['token'] as String,
          userId: data['user']['id'] as String,
          phone: phone.value,
        );
        Get.offAllNamed(Routes.home);
      }
    } catch (e) {
      errorMessage.value = 'Invalid OTP. Try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await AuthStorage.clear();
    Get.offAllNamed(Routes.phone);
  }
}
