import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/verification_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/loading_button.dart';

class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(VerificationController());
    c.loadStatus();

    return Scaffold(
      appBar: AppBar(title: const Text('Verification')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(() => _statusBanner(c.status.value)),
          const SizedBox(height: 12),
          const Text(
            'Upload your NID and a selfie. Required to post routes or join rides.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Obx(() => _photoPicker('NID — Front', c.nidFrontPath.value,
              () => c.pick('nidFront'))),
          Obx(() => _photoPicker(
              'NID — Back', c.nidBackPath.value, () => c.pick('nidBack'))),
          Obx(() => _photoPicker(
              'Selfie holding NID', c.selfiePath.value, () => c.pick('selfie'))),
          const SizedBox(height: 16),
          Obx(() => c.errorMessage.value.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(c.errorMessage.value,
                      style: const TextStyle(color: AppColors.danger)),
                )),
          Obx(() => LoadingButton(
                label: 'Submit for review',
                loading: c.isSubmitting.value,
                onPressed: () async {
                  final ok = await c.submit();
                  if (ok) {
                    Get.snackbar('Submitted',
                        'We will review and notify you shortly.');
                    Get.back();
                  }
                },
              )),
        ],
      ),
    );
  }

  Widget _statusBanner(String status) {
    final (label, color) = switch (status) {
      'approved' => ('Verified ✓', AppColors.success),
      'pending' => ('Under review', AppColors.accent),
      'rejected' => ('Rejected — please re-submit', AppColors.danger),
      _ => ('Not verified yet', AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _photoPicker(String label, String path, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: path.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_a_photo, size: 32),
                      const SizedBox(height: 8),
                      Text(label),
                    ],
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child:
                      Image.file(File(path), fit: BoxFit.cover, width: double.infinity),
                ),
        ),
      ),
    );
  }
}
