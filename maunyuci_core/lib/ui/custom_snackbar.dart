import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';
import 'custom_error_modal.dart';

class CustomSnackbar {
  static void show({
    required String title,
    required String message,
    required String type,
  }) {
    Color backgroundColor;
    const Color textColor = AppColors.white;
    IconData icon;

    switch (type.toLowerCase()) {
      case 'error':
        // Error memakai bottom sheet agar lebih jelas dan konsisten.
        CustomErrorModal.show(title: title, message: message);
        return;
      case 'warning':
        backgroundColor = AppColors.orange700;
        icon = Icons.warning_amber_rounded;
        break;
      case 'success':
        backgroundColor = AppColors.success600;
        icon = Icons.check_circle_outline_rounded;
        break;
      case 'info':
      default:
        backgroundColor = AppColors.primary500;
        icon = Icons.info_outline_rounded;
        break;
    }

    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: textColor,
      icon: Icon(icon, color: textColor),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      isDismissible: true,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 300),
      boxShadows: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.1),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static void showSuccess(String title, String message) {
    show(title: title, message: message, type: 'success');
  }

  static void showError(String title, String message) {
    CustomErrorModal.show(title: title, message: message);
  }

  static void showWarning(String title, String message) {
    show(title: title, message: message, type: 'warning');
  }

  static void showInfo(String title, String message) {
    show(title: title, message: message, type: 'info');
  }
}
