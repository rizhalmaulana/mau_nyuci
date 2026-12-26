import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_store_controller.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/app_colors.dart';

class RegisterStoreView extends GetView<RegisterStoreController> {
  const RegisterStoreView({super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Buka Toko Laundry',
          style: AppFonts.fInterSubheadingSemibold.copyWith(
            color: AppColors.textPrimary,
            fontSize: R.sp(18),
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: R.r(20)),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: R.w(16), vertical: R.h(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(R.w(16)),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(R.r(16)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(R.r(10)),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(R.r(12)),
                      ),
                      child: Icon(Icons.storefront_rounded, color: Colors.white, size: R.r(28)),
                    ),
                    SizedBox(width: R.w(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mitra Baru MauNyuci',
                            style: AppFonts.fInterBodySemibold.copyWith(
                              color: Colors.white,
                              fontSize: R.sp(15),
                            ),
                          ),
                          SizedBox(height: R.h(2)),
                          Text(
                            'Lengkapi data tokomu untuk mulai menerima pesanan laundry!',
                            style: AppFonts.fInterCaptionRegular.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: R.sp(12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: R.h(20)),

              // Card Form
              Container(
                padding: EdgeInsets.all(R.w(16)),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(R.r(16)),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Foto Toko
                    _buildSectionHeader('Foto Toko', 'Wajib diunggah (tampak depan toko)'),
                    SizedBox(height: R.h(8)),
                    Obx(() => GestureDetector(
                      onTap: controller.pickImage,
                      child: Container(
                        height: R.h(170),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(R.r(12)),
                          border: Border.all(
                            color: controller.imageError.value.isNotEmpty
                                ? AppColors.danger
                                : Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: controller.selectedImage.value != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(R.r(11)),
                                child: Image.file(
                                  controller.selectedImage.value!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: R.r(44),
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(height: R.h(8)),
                                  Text(
                                    'Pilih Foto Toko dari Galeri',
                                    style: AppFonts.fInterBodySmallMedium.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  SizedBox(height: R.h(4)),
                                  Text(
                                    'Format JPG, PNG (Maks. 5 MB)',
                                    style: AppFonts.fInterCaptionRegular.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    )),
                    Obx(() {
                      if (controller.imageError.value.isNotEmpty) {
                        return Padding(
                          padding: EdgeInsets.only(top: R.h(6), left: R.w(4)),
                          child: Text(
                            controller.imageError.value,
                            style: AppFonts.fInterCaptionRegular.copyWith(color: AppColors.danger),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    SizedBox(height: R.h(20)),
                    const Divider(height: 1),
                    SizedBox(height: R.h(20)),

                    // Informasi Toko
                    _buildSectionHeader('Informasi Dasar Toko', 'Nama dan kontak resmi toko'),
                    SizedBox(height: R.h(12)),

                    _buildFieldLabel('Nama Toko Laundry *'),
                    Obx(() => _buildTextField(
                      controller: controller.nameController,
                      hint: 'Contoh: MauNyuci Express Barokah',
                      errorText: controller.nameError.value,
                      prefixIcon: Icons.store_mall_directory_outlined,
                    )),
                    SizedBox(height: R.h(16)),

                    _buildFieldLabel('Nomor WhatsApp / Kontak Toko *'),
                    Obx(() => _buildTextField(
                      controller: controller.phoneController,
                      hint: 'Contoh: 081234567890',
                      keyboardType: TextInputType.phone,
                      errorText: controller.phoneError.value,
                      prefixIcon: Icons.phone_android_outlined,
                    )),

                    SizedBox(height: R.h(20)),
                    const Divider(height: 1),
                    SizedBox(height: R.h(20)),

                    // Lokasi Toko
                    _buildSectionHeader('Lokasi Toko', 'Alamat dan titik koordinat peta'),
                    SizedBox(height: R.h(12)),

                    _buildFieldLabel('Alamat Lengkap *'),
                    Obx(() => _buildTextField(
                      controller: controller.addressController,
                      hint: 'Alamat lengkap toko Anda...',
                      errorText: controller.addressError.value,
                      maxLines: 3,
                      prefixIcon: Icons.location_on_outlined,
                    )),
                    SizedBox(height: R.h(10)),

                    // Tombol Pilih Peta
                    OutlinedButton.icon(
                      onPressed: controller.pickLocation,
                      icon: Icon(Icons.map_outlined, color: AppColors.primary, size: R.r(20)),
                      label: Text(
                        'Pilih Titik Lokasi di Peta',
                        style: AppFonts.fInterBodySmallSemibold.copyWith(color: AppColors.primary),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                        padding: EdgeInsets.symmetric(horizontal: R.w(16), vertical: R.h(12)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(R.r(10)),
                        ),
                      ),
                    ),

                    Obx(() {
                      if (controller.latitude.value != 0.0) {
                        return Padding(
                          padding: EdgeInsets.only(top: R.h(8)),
                          child: Container(
                            padding: EdgeInsets.all(R.w(10)),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(R.r(8)),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_rounded, color: Colors.green.shade700, size: R.r(18)),
                                SizedBox(width: R.w(8)),
                                Expanded(
                                  child: Text(
                                    'Koordinat terpilih: ${controller.latitude.value.toStringAsFixed(5)}, ${controller.longitude.value.toStringAsFixed(5)}',
                                    style: AppFonts.fInterCaptionRegular.copyWith(
                                      color: Colors.green.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    SizedBox(height: R.h(20)),
                    const Divider(height: 1),
                    SizedBox(height: R.h(20)),

                    // Jam Operasional
                    _buildSectionHeader('Jam Operasional', 'Atur jam buka dan tutup toko setiap hari'),
                    SizedBox(height: R.h(12)),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Jam Buka *'),
                              Obx(() => _buildTimePickerField(
                                context: context,
                                timeText: controller.openTime.value,
                                errorText: controller.openTimeError.value,
                                isOpenTime: true,
                              )),
                            ],
                          ),
                        ),
                        SizedBox(width: R.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Jam Tutup *'),
                              Obx(() => _buildTimePickerField(
                                context: context,
                                timeText: controller.closeTime.value,
                                errorText: controller.closeTimeError.value,
                                isOpenTime: false,
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: R.h(20)),
                    const Divider(height: 1),
                    SizedBox(height: R.h(20)),

                    // Layanan Antar Jemput
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Layanan Antar Jemput',
                                style: AppFonts.fInterBodySemibold.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: R.h(2)),
                              Text(
                                'Aktifkan jika toko menyediakan jasa antar jemput laundry',
                                style: AppFonts.fInterCaptionRegular.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Obx(() => Switch(
                          value: controller.hasPickupDeliveryService.value,
                          onChanged: controller.togglePickupDelivery,
                          activeColor: AppColors.primary,
                        )),
                      ],
                    ),

                    Obx(() {
                      if (controller.hasPickupDeliveryService.value) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: R.h(16)),
                            _buildFieldLabel('Biaya Antar Jemput (Rp) *'),
                            _buildTextField(
                              controller: controller.pickupFeeController,
                              hint: 'Contoh: 10000',
                              keyboardType: TextInputType.number,
                              errorText: controller.pickupFeeError.value,
                              prefixIcon: Icons.delivery_dining_outlined,
                            ),
                            SizedBox(height: R.h(12)),
                            _buildFieldLabel('Minimal Nilai Pesanan Antar Jemput (Rp) *'),
                            _buildTextField(
                              controller: controller.minOrderController,
                              hint: 'Contoh: 30000',
                              keyboardType: TextInputType.number,
                              errorText: controller.minOrderError.value,
                              prefixIcon: Icons.shopping_bag_outlined,
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                  ],
                ),
              ),

              SizedBox(height: R.h(24)),

              // Tombol Submit
              SizedBox(
                width: double.infinity,
                child: Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : controller.registerStore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                    padding: EdgeInsets.symmetric(vertical: R.h(16)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(R.r(12)),
                    ),
                    elevation: 0,
                  ),
                  child: controller.isLoading.value
                      ? SizedBox(
                          height: R.r(22),
                          width: R.r(22),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Daftarkan Toko Saya',
                          style: AppFonts.fInterBodySemibold.copyWith(
                            color: Colors.white,
                            fontSize: R.sp(16),
                          ),
                        ),
                )),
              ),
              SizedBox(height: R.h(24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppFonts.fInterBodySemibold.copyWith(
            color: AppColors.textPrimary,
            fontSize: R.sp(15),
          ),
        ),
        SizedBox(height: R.h(2)),
        Text(
          subtitle,
          style: AppFonts.fInterCaptionRegular.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: R.h(6)),
      child: Text(
        label,
        style: AppFonts.fInterBodySmallMedium.copyWith(
          color: AppColors.textPrimary,
          fontSize: R.sp(13),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required String errorText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: AppFonts.fInterBodySmallRegular.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppFonts.fInterBodySmallRegular.copyWith(color: Colors.grey.shade400),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppColors.textSecondary, size: R.r(20)) : null,
            contentPadding: EdgeInsets.symmetric(horizontal: R.w(14), vertical: R.h(12)),
            filled: true,
            fillColor: Colors.grey.shade50,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.r(10)),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.r(10)),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.r(10)),
              borderSide: const BorderSide(color: AppColors.danger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(R.r(10)),
              borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
            ),
          ),
        ),
        if (errorText.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: R.h(4), left: R.w(4)),
            child: Text(
              errorText,
              style: AppFonts.fInterCaptionRegular.copyWith(color: AppColors.danger),
            ),
          ),
      ],
    );
  }

  Widget _buildTimePickerField({
    required BuildContext context,
    required String timeText,
    required String errorText,
    required bool isOpenTime,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => controller.selectTime(context, isOpenTime),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: R.w(12), vertical: R.h(12)),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(R.r(10)),
              border: Border.all(
                color: errorText.isNotEmpty ? AppColors.danger : Colors.grey.shade300,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, color: AppColors.primary, size: R.r(18)),
                    SizedBox(width: R.w(8)),
                    Text(
                      timeText.isNotEmpty ? timeText : '--:--',
                      style: AppFonts.fInterBodySmallMedium.copyWith(
                        color: timeText.isNotEmpty ? AppColors.textPrimary : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.arrow_drop_down_rounded, color: AppColors.textSecondary, size: R.r(22)),
              ],
            ),
          ),
        ),
        if (errorText.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: R.h(4), left: R.w(4)),
            child: Text(
              errorText,
              style: AppFonts.fInterCaptionRegular.copyWith(color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}
