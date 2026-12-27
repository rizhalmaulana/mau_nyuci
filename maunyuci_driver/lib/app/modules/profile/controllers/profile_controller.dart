import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:maunyuci_core/maunyuci_core.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/custom_confirm_modal.dart';
import '../../../core/widgets/custom_snackbar.dart';
import '../../../data/models/driver_profile_model.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/driver_provider.dart';
import '../../../routes/app_pages.dart';

class ProfileController extends GetxController {
  final DriverProvider _driverProvider;

  ProfileController(this._driverProvider);

  final isLoading = true.obs;
  final isLoggingOut = false.obs;
  final profile = Rxn<DriverProfileModel>();

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  String get initials {
    final name = profile.value?.name.trim() ?? '';
    if (name.isEmpty) return 'D';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.length >= 2
        ? name.substring(0, 2).toUpperCase()
        : name.toUpperCase();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      final data = await _driverProvider.getProfile();
      profile.value = data;
      if (data.name.isNotEmpty) {
        await SecureStorageHelper.write('full_name', data.name);
      }
    } catch (e) {
      CustomSnackbar.showError(
        'Gagal Memuat Profil',
        ApiClient.handleErrorMessage(e),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleAvailability(bool value) async {
    if (profile.value == null) return;
    try {
      // Optimistic update
      profile.value = DriverProfileModel(
        id: profile.value!.id,
        name: profile.value!.name,
        email: profile.value!.email,
        phoneNumber: profile.value!.phoneNumber,
        vehiclePlateNumber: profile.value!.vehiclePlateNumber,
        vehicleType: profile.value!.vehicleType,
        isAvailable: value,
        unsettledCash: profile.value!.unsettledCash,
        photoUrl: profile.value!.photoUrl,
      );

      await _driverProvider.updateStatus(value);
      CustomSnackbar.showSuccess(
        'Status Diperbarui',
        value
            ? 'Anda sekarang Online dan siap menerima tugas.'
            : 'Anda sekarang Offline.',
      );
    } catch (e) {
      fetchProfile();
      CustomSnackbar.showError(
        'Gagal Memperbarui Status',
        ApiClient.handleErrorMessage(e),
      );
    }
  }

  Future<void> logout() async {
    final confirmed = await CustomConfirmModal.show<bool>(
      title: 'Konfirmasi Keluar',
      message:
          'Kamu yakin mau keluar dari aplikasi Driver? Pastikan tidak ada tugas yang belum beres ya.',
      textCancel: 'Batal',
      textConfirm: 'Keluar',
      confirmColor: AppColors.danger,
      icon: Icons.logout_rounded,
      onConfirm: () => Get.back(result: true),
    );
    if (confirmed != true) return;

    isLoggingOut.value = true;
    try {
      await LocationService.stopService();
      try {
        final refreshToken = await SecureStorageHelper.getRefreshToken();
        await AuthProvider(ApiClientNetwork())
            .logout(refreshToken: refreshToken);
      } catch (e) {
        debugPrint('Backend Logout Error (ignored): $e');
      }
      await SecureStorageHelper.clearAll();
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      CustomSnackbar.showError('Gagal Logout', 'Terjadi kesalahan: $e');
    } finally {
      isLoggingOut.value = false;
    }
  }
}
