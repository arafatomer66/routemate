import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/network_service.dart';
import '../../../core/constants/api_constants.dart';

class VerificationController extends GetxController {
  final picker = ImagePicker();

  final nidFrontPath = ''.obs;
  final nidBackPath = ''.obs;
  final selfiePath = ''.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;
  final status = 'unverified'.obs;

  Future<void> loadStatus() async {
    try {
      final res = await NetworkService.instance.dio.get('/auth/me');
      status.value = res.data['verificationStatus'] ?? 'unverified';
    } catch (_) {}
  }

  Future<void> pick(String which) async {
    final source =
        which == 'selfie' ? ImageSource.camera : ImageSource.gallery;
    final f = await picker.pickImage(source: source, maxWidth: 1600);
    if (f == null) return;
    if (which == 'nidFront') nidFrontPath.value = f.path;
    if (which == 'nidBack') nidBackPath.value = f.path;
    if (which == 'selfie') selfiePath.value = f.path;
  }

  /// MVP shortcut: skip real upload — backend stores file URLs as strings.
  /// Production: upload to S3/R2, then submit returned URLs here.
  Future<bool> submit() async {
    if (nidFrontPath.value.isEmpty ||
        nidBackPath.value.isEmpty ||
        selfiePath.value.isEmpty) {
      errorMessage.value = 'Add all three photos.';
      return false;
    }
    isSubmitting.value = true;
    errorMessage.value = '';
    try {
      final res = await NetworkService.instance.dio.post(
        ApiConstants.verification,
        data: {
          'nidFrontUrl': 'file://${nidFrontPath.value}',
          'nidBackUrl': 'file://${nidBackPath.value}',
          'selfieUrl': 'file://${selfiePath.value}',
        },
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        status.value = 'pending';
        return true;
      }
      return false;
    } catch (e) {
      errorMessage.value = 'Could not submit. Try again.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
