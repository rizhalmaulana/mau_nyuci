import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:maunyuci_core/maunyuci_core.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_confirm_modal.dart';
import '../../../core/widgets/custom_snackbar.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/driver_provider.dart';
import '../../../data/models/driver_task_model.dart';
import '../../../core/services/location_service.dart';

class HomeController extends GetxController {
  final DriverProvider _driverProvider;

  HomeController(this._driverProvider);

  final driverName = 'Driver'.obs;
  final unsettledCash = 0.0.obs;
  final pickupTasks = <DriverTaskModel>[].obs;
  final deliveryTasks = <DriverTaskModel>[].obs;
  final isLoading = false.obs;
  final selectedTaskTab = 0.obs; // 0 = Jemput, 1 = Antar
  final lastUpdated = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadDriverName();
    fetchData();
    _initLocationService();
  }

  Future<void> _loadDriverName() async {
    try {
      final savedName = await SecureStorageHelper.read('full_name');
      if (savedName != null && savedName.isNotEmpty) {
        driverName.value = savedName;
      }
      final profile = await _driverProvider.getProfile();
      if (profile.name.isNotEmpty) {
        driverName.value = profile.name;
        await SecureStorageHelper.write('full_name', profile.name);
      }
    } catch (_) {
      // Fallback ke 'Driver' jika gagal memuat profil
    }
  }

  void selectTaskTab(int index) {
    selectedTaskTab.value = index;
  }

  Future<void> _initLocationService() async {
    await LocationService.initialize();
    await LocationService.startService();
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchUnsettledCash(),
        fetchTasks(),
      ]);
      lastUpdated.value = DateFormat('dd-MM-yyyy | HH:mm').format(DateTime.now());
    } catch (e) {
      CustomSnackbar.showError('Gagal Memuat Data', ApiClient.handleErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUnsettledCash() async {
    try {
      final data = await _driverProvider.getUnsettledCash();
      unsettledCash.value = (data['amount'] ?? 0.0).toDouble();
    } catch (e) {
      // Tangani error diam-diam atau log
    }
  }

  Future<void> fetchTasks() async {
    try {
      final tasks = await _driverProvider.getTasks();
      pickupTasks.clear();
      deliveryTasks.clear();

      for (var task in tasks) {
        // Asumsi struktur data: ada field 'taskType' dengan value 'Pickup' atau 'Delivery'
        final type = task.taskType;
        if (type.toLowerCase() == 'pickup') {
          pickupTasks.add(task);
        } else if (type.toLowerCase() == 'delivery') {
          deliveryTasks.add(task);
        }
      }
    } catch (e) {
      // Tangani error
    }
  }
  
  Future<void> logout() async {
    final confirmed = await CustomConfirmModal.show<bool>(
      title: 'Keluar dari Akun?',
      message: 'Kamu yakin mau keluar? Pastikan tidak ada tugas yang belum beres ya.',
      textCancel: 'Batal',
      textConfirm: 'Ya, Keluar',
      confirmColor: AppColors.danger,
      icon: Icons.logout_rounded,
      onConfirm: () => Get.back(result: true),
    );
    if (confirmed != true) return;

    await LocationService.stopService();
    try {
      final refreshToken = await SecureStorageHelper.getRefreshToken();
      await AuthProvider(ApiClientNetwork()).logout(refreshToken: refreshToken);
    } catch (e) {
      debugPrint('Backend Logout Error (ignored): $e');
    }

    await SecureStorageHelper.clearAll();
    Get.offAllNamed('/login');
  }
}
