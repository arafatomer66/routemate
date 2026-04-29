import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../controllers/auth_controller.dart';
import '../../../core/constants/app_colors.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the\n6-digit code',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 12),
              Obx(() => RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                          height: 1.4),
                      children: [
                        const TextSpan(text: 'Sent to '),
                        TextSpan(
                            text: auth.phone.value,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )),
              const SizedBox(height: 32),
              PinCodeTextField(
                appContext: context,
                length: 6,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                autoFocus: true,
                cursorColor: AppColors.primary,
                textStyle: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: 58,
                  fieldWidth: 48,
                  borderWidth: 1.2,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.border,
                  selectedColor: AppColors.primary,
                  activeFillColor: AppColors.surfaceMuted,
                  inactiveFillColor: AppColors.surfaceMuted,
                  selectedFillColor: AppColors.surface,
                ),
                enableActiveFill: true,
                onChanged: (v) => auth.otp.value = v,
                onCompleted: auth.verifyOtp,
              ),
              const SizedBox(height: 12),
              Obx(() => auth.errorMessage.value.isEmpty
                  ? const SizedBox.shrink()
                  : Row(
                      children: [
                        const Icon(Icons.error_outline,
                            size: 16, color: AppColors.danger),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(auth.errorMessage.value,
                              style: const TextStyle(
                                  color: AppColors.danger, fontSize: 13)),
                        ),
                      ],
                    )),
              const Spacer(),
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: auth.isLoading.value
                          ? null
                          : () => auth.verifyOtp(auth.otp.value),
                      child: auth.isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.4))
                          : const Text('Verify'),
                    ),
                  )),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
