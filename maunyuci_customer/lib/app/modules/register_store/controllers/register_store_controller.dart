import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart' hide FormData, MultipartFile, Response;
import 'package:maunyuci_core/maunyuci_core.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../core/widgets/custom_location_picker.dart';
import '../../../core/widgets/custom_error_modal.dart';
import '../../../data/providers/store_provider.dart';
import '../../../routes/app_pages.dart';

class RegisterStoreController extends GetxController {
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();
  final openTimeController = TextEditingController();
  final closeTimeController = TextEditingController();
  final pickupFeeController = TextEditingController();
  final minOrderController = TextEditingController();

  final StoreProvider _storeProvider = StoreProvider();

  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var hasPickupDeliveryService = true.obs;
  var selectedAddress = ''.obs;
  var openTime = ''.obs;
  var closeTime = ''.obs;

  var nameError = ''.obs;
  var addressError = ''.obs;
  var phoneError = ''.obs;
  var openTimeError = ''.obs;
  var closeTimeError = ''.obs;
  var pickupFeeError = ''.obs;
  var minOrderError = ''.obs;
  var imageError = ''.obs;

  var isLoading = false.obs;
  var selectedImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    openTimeController.text = '08:00';
    openTime.value = '08:00';
    closeTimeController.text = '20:00';
    closeTime.value = '20:00';
    _loadUserPhone();
  }

  Future<void> _loadUserPhone() async {
    try {
      final savedPhone = await SecureStorageHelper.read('saved_phone');
      if (savedPhone != null && savedPhone.isNotEmpty) {
        phoneController.text = savedPhone;
      }
    } catch (e) {
      debugPrint('Error loading saved phone: $e');
    }
  }

  void togglePickupDelivery(bool value) {
    hasPickupDeliveryService.value = value;
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      selectedImage.value = File(image.path);
      imageError.value = '';
    }
  }

  Future<void> pickLocation() async {
    final result = await Get.bottomSheet(
      const CustomLocationPicker(),
      isScrollControlled: true,
    );
    if (result != null && result is Map) {
      final addr = result['address']?.toString() ?? '';
      addressController.text = addr;
      selectedAddress.value = addr;
      latitude.value = double.tryParse(result['lat']?.toString() ?? '0') ?? 0.0;
      longitude.value = double.tryParse(result['lng']?.toString() ?? '0') ?? 0.0;
      addressError.value = '';
    }
  }

  Future<void> selectTime(BuildContext context, bool isOpenTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isOpenTime 
          ? const TimeOfDay(hour: 8, minute: 0) 
          : const TimeOfDay(hour: 20, minute: 0),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final String formattedTime =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      if (isOpenTime) {
        openTimeController.text = formattedTime;
        openTime.value = formattedTime;
        openTimeError.value = '';
      } else {
        closeTimeController.text = formattedTime;
        closeTime.value = formattedTime;
        closeTimeError.value = '';
      }
      _validateTimeRealtime();
    }
  }

  void _validateTimeRealtime() {
    if (openTimeController.text.isNotEmpty && closeTimeController.text.isNotEmpty) {
      int openH = int.parse(openTimeController.text.split(':')[0]);
      int openM = int.parse(openTimeController.text.split(':')[1]);
      int closeH = int.parse(closeTimeController.text.split(':')[0]);
      int closeM = int.parse(closeTimeController.text.split(':')[1]);

      int openMinutes = openH * 60 + openM;
      int closeMinutes = closeH * 60 + closeM;

      if (openMinutes >= closeMinutes) {
        closeTimeError.value = 'Waktu tutup harus lebih besar dari waktu buka';
      } else {
        closeTimeError.value = '';
      }
    }
  }

  bool _validateForm() {
    bool isValid = true;
    nameError.value = '';
    addressError.value = '';
    phoneError.value = '';
    openTimeError.value = '';
    closeTimeError.value = '';
    pickupFeeError.value = '';
    minOrderError.value = '';
    imageError.value = '';

    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Nama toko wajib diisi';
      isValid = false;
    }

    if (addressController.text.trim().isEmpty) {
      addressError.value = 'Alamat toko wajib dipilih';
      isValid = false;
    }

    String phone = phoneController.text.trim();
    if (phone.isEmpty) {
      phoneError.value = 'Nomor WhatsApp toko wajib diisi';
      isValid = false;
    } else if (!phone.startsWith('08')) {
      phoneError.value = 'Nomor HP harus diawali dengan 08';
      isValid = false;
    } else if (phone.length < 9 || phone.length > 15) {
      phoneError.value = 'Nomor HP tidak valid';
      isValid = false;
    }

    if (openTimeController.text.isEmpty) {
      openTimeError.value = 'Waktu buka wajib diisi';
      isValid = false;
    }

    if (closeTimeController.text.isEmpty) {
      closeTimeError.value = 'Waktu tutup wajib diisi';
      isValid = false;
    }

    if (openTimeController.text.isNotEmpty && closeTimeController.text.isNotEmpty) {
      int openH = int.parse(openTimeController.text.split(':')[0]);
      int openM = int.parse(openTimeController.text.split(':')[1]);
      int closeH = int.parse(closeTimeController.text.split(':')[0]);
      int closeM = int.parse(closeTimeController.text.split(':')[1]);

      int openMinutes = openH * 60 + openM;
      int closeMinutes = closeH * 60 + closeM;

      if (openMinutes >= closeMinutes) {
        closeTimeError.value = 'Waktu tutup harus lebih besar dari waktu buka';
        isValid = false;
      }
    }

    if (hasPickupDeliveryService.value) {
      if (pickupFeeController.text.trim().isEmpty) {
        pickupFeeError.value = 'Biaya antar jemput wajib diisi jika layanan aktif';
        isValid = false;
      }
      if (minOrderController.text.trim().isEmpty) {
        minOrderError.value = 'Minimal pesanan wajib diisi jika layanan aktif';
        isValid = false;
      }
    }

    if (selectedImage.value == null) {
      imageError.value = 'Foto toko wajib diunggah';
      isValid = false;
    }

    return isValid;
  }

  Future<void> registerStore() async {
    if (!_validateForm()) return;

    int openH = int.parse(openTimeController.text.split(':')[0]);
    int openM = int.parse(openTimeController.text.split(':')[1]);
    int closeH = int.parse(closeTimeController.text.split(':')[0]);
    int closeM = int.parse(closeTimeController.text.split(':')[1]);

    int diffMinutes = (closeH * 60 + closeM) - (openH * 60 + openM);
    if (diffMinutes <= 180) {
      Get.defaultDialog(
        title: 'Konfirmasi Jam Operasional',
        titleStyle: AppFonts.fInterBodySemibold,
        middleText: 'Apakah Anda yakin toko hanya buka 3 jam atau kurang per hari?',
        middleTextStyle: AppFonts.fInterBodySmallRegular,
        textConfirm: 'Ya, Yakin',
        textCancel: 'Batal',
        confirmTextColor: AppColors.white,
        buttonColor: AppColors.primary,
        onConfirm: () {
          Get.back();
          _proceedRegister();
        },
      );
    } else {
      _proceedRegister();
    }
  }

  Future<void> _proceedRegister() async {
    try {
      isLoading.value = true;

      double pickupFee = 0;
      double minOrder = 0;

      if (hasPickupDeliveryService.value) {
        pickupFee = double.tryParse(pickupFeeController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        minOrder = double.tryParse(minOrderController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
      }

      final data = FormData.fromMap({
        "Name": nameController.text.trim(),
        "Address": addressController.text.trim(),
        "Latitude": latitude.value,
        "Longitude": longitude.value,
        "PhoneNumber": phoneController.text.trim(),
        "OperatingHours": '${openTimeController.text.trim()} - ${closeTimeController.text.trim()}',
        "OpenTime": openTimeController.text.trim(),
        "CloseTime": closeTimeController.text.trim(),
        "HasPickupDeliveryService": hasPickupDeliveryService.value,
        "PickupDeliveryFee": pickupFee,
        "MinOrderForPickup": minOrder,
        "ImageFile": await MultipartFile.fromFile(
          selectedImage.value!.path,
          filename: selectedImage.value!.path.split('/').last,
        ),
      });

      final response = await _storeProvider.registerStore(data);

      if (response.success) {
        _showSuccessDialog();
      } else {
        CustomErrorModal.show(
          title: 'Pendaftaran Gagal',
          message: response.message ?? 'Gagal mendaftarkan toko laundry Anda.',
        );
      }
    } catch (e) {
      CustomErrorModal.show(
        title: 'Kesalahan Sistem',
        message: 'Terjadi kesalahan saat memproses pendaftaran toko: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _showSuccessDialog() {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(R.r(24)),
          ),
          child: Padding(
            padding: EdgeInsets.all(R.w(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(R.r(16)),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.storefront_rounded,
                    color: AppColors.primary,
                    size: R.r(48),
                  ),
                ),
                SizedBox(height: R.h(16)),
                Text(
                  'Toko Berhasil Didaftarkan! 🎉',
                  textAlign: TextAlign.center,
                  style: AppFonts.fInterSubheadingSemibold.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: R.sp(18),
                  ),
                ),
                SizedBox(height: R.h(8)),
                Text(
                  'Selamat! Toko laundry Anda kini sudah aktif dan akun Anda telah terdaftar sebagai Pemilik Toko (Owner).\n\nUntuk mengelola pesanan masuk, katalog layanan, kasir, dan cetak nota, silakan buka aplikasi MauNyuci Store menggunakan akun Anda.',
                  textAlign: TextAlign.center,
                  style: AppFonts.fInterBodySmallRegular.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: R.h(24)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      openStoreApp();
                      Get.offAllNamed(Routes.MAIN);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: EdgeInsets.symmetric(vertical: R.h(14)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(R.r(12)),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Buka Aplikasi MauNyuci Store',
                      style: AppFonts.fInterBodySmallSemibold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: R.h(8)),
                TextButton(
                  onPressed: () {
                    Get.back();
                    Get.offAllNamed(Routes.MAIN);
                  },
                  child: Text(
                    'Nanti Saja (Kembali ke Beranda)',
                    style: AppFonts.fInterBodySmallMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> openStoreApp() async {
    const androidPackage = 'com.beyondtalent.maunyuci_store';
    final marketUri = Uri.parse('market://details?id=$androidPackage');
    final playStoreUri = Uri.parse('https://play.google.com/store/apps/details?id=$androidPackage');

    try {
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(playStoreUri)) {
        await launchUrl(playStoreUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching store app: $e');
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    openTimeController.dispose();
    closeTimeController.dispose();
    pickupFeeController.dispose();
    minOrderController.dispose();
    super.onClose();
  }
}
