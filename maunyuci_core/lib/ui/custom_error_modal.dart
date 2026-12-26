import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';
import 'app_fonts.dart';
import 'responsive_helper.dart';

class CustomErrorModal extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback? onPressed;
  final bool isNoSignal;

  const CustomErrorModal({
    super.key,
    required this.title,
    required this.message,
    required this.buttonText,
    this.onPressed,
    this.isNoSignal = false,
  });

  static void show({
    required String title,
    required String message,
    String buttonText = 'Mengerti',
    VoidCallback? onPressed,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    final bool isOfflineError = message.toLowerCase().contains('koneksi') ||
        message.toLowerCase().contains('jaringan') ||
        message.toLowerCase().contains('offline') ||
        message.toLowerCase().contains('sinyal') ||
        message.toLowerCase().contains('timeout');

    Get.bottomSheet(
      CustomErrorModal(
        title: title,
        message: message,
        buttonText: buttonText,
        onPressed: onPressed,
        isNoSignal: isOfflineError,
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(R.r(24))),
      ),
      padding: EdgeInsets.only(
        top: R.h(12),
        left: R.w(24),
        right: R.w(24),
        bottom: R.h(24),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle pill
            Center(
              child: Container(
                width: R.w(48),
                height: R.h(4),
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(R.r(4)),
                ),
              ),
            ),
            SizedBox(height: R.h(24)),
            // Error Icon
            Container(
              padding: EdgeInsets.all(R.r(16)),
              decoration: BoxDecoration(
                color: AppColors.danger50,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.danger100,
                  width: 8,
                ),
              ),
              child: Icon(
                isNoSignal
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                color: AppColors.danger600,
                size: R.r(40),
              ),
            ),
            SizedBox(height: R.h(20)),
            Text(
              title,
              style: AppFonts.inter(
                fontSize: R.sp(18),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: R.h(12)),
            Text(
              message,
              style: AppFonts.inter(
                fontSize: R.sp(12),
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: R.h(32)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.back();
                  if (onPressed != null) onPressed!();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger600,
                  padding: EdgeInsets.symmetric(vertical: R.h(16)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(R.r(12)),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  buttonText,
                  style: AppFonts.inter(
                    fontSize: R.sp(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
