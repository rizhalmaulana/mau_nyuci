import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../core/widgets/custom_shimmer.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        title: Text(
          'Akun & Pengaturan',
          style: AppFonts.inter(
            fontSize: R.sp(18),
            fontWeight: FontWeight.bold,
            color: AppColors.black87,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.fetchProfile,
        child: Obx(() {
          if (controller.isLoading.value && controller.profile.value == null) {
            return CustomShimmer.profile();
          }

          final profile = controller.profile.value;
          if (profile == null) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: R.h(140)),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_off_outlined,
                        size: R.r(56),
                        color: AppColors.grey400,
                      ),
                      SizedBox(height: R.h(12)),
                      Text(
                        'Gagal memuat data profil.',
                        style: AppFonts.inter(
                          fontSize: R.sp(14),
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: R.h(16)),
                      ElevatedButton(
                        onPressed: controller.fetchProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: R.w(24),
                            vertical: R.h(12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(R.r(12)),
                          ),
                        ),
                        child: Text(
                          'Coba Lagi',
                          style: AppFonts.inter(
                            fontSize: R.sp(14),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          final hasPhoto =
              profile.photoUrl != null && profile.photoUrl!.isNotEmpty;
          final vehicleLabel =
              '${profile.vehicleType ?? 'Driver'} • ${profile.vehiclePlateNumber ?? '-'}';
          final hasUnsettledCash = profile.unsettledCash > 0;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: R.w(16),
              right: R.w(16),
              top: R.w(16),
              bottom: R.h(32) + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- HEADER: USER PROFILE (identik Customer & Store) ---
                Container(
                  padding: EdgeInsets.all(R.w(16)),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(R.r(16)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: R.r(64),
                        height: R.r(64),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.1),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: hasPhoto
                            ? CachedNetworkImage(
                                imageUrl: profile.photoUrl!,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Padding(
                                  padding: EdgeInsets.all(R.r(16)),
                                  child: const CircularProgressIndicator(
                                    color: AppColors.primary,
                                    strokeWidth: 2,
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Center(
                                  child: Text(
                                    controller.initials,
                                    style: AppFonts.inter(
                                      color: AppColors.primary,
                                      fontSize: R.sp(20),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  controller.initials,
                                  style: AppFonts.inter(
                                    color: AppColors.primary,
                                    fontSize: R.sp(20),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                      ),
                      SizedBox(width: R.w(16)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name.isNotEmpty
                                  ? profile.name
                                  : 'Mitra Driver',
                              style: AppFonts.inter(
                                fontSize: R.sp(16),
                                fontWeight: FontWeight.bold,
                                color: AppColors.black87,
                              ),
                            ),
                            SizedBox(height: R.h(4)),
                            Text(
                              (profile.phoneNumber != null &&
                                      profile.phoneNumber!.isNotEmpty)
                                  ? profile.phoneNumber!
                                  : (profile.email.isNotEmpty
                                      ? profile.email
                                      : '-'),
                              style: AppFonts.inter(
                                fontSize: R.sp(12),
                                color: AppColors.grey600,
                              ),
                            ),
                            SizedBox(height: R.h(6)),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: R.w(8),
                                vertical: R.h(3),
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(R.r(6)),
                              ),
                              child: Text(
                                vehicleLabel,
                                style: AppFonts.inter(
                                  fontSize: R.sp(11),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: R.h(20)),

                // --- SECTION: OPERASIONAL ---
                Padding(
                  padding: EdgeInsets.only(left: R.w(4), bottom: R.h(8)),
                  child: Text(
                    'Status Operasional',
                    style: AppFonts.inter(
                      fontSize: R.sp(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey600,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(R.w(16)),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(R.r(16)),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(R.r(10)),
                        decoration: BoxDecoration(
                          color: profile.isAvailable
                              ? AppColors.success50
                              : AppColors.orange50,
                          borderRadius: BorderRadius.circular(R.r(12)),
                        ),
                        child: Icon(
                          profile.isAvailable
                              ? Icons.check_circle_outline_rounded
                              : Icons.pause_circle_outline_rounded,
                          color: profile.isAvailable
                              ? AppColors.success600
                              : AppColors.orange700,
                          size: R.r(24),
                        ),
                      ),
                      SizedBox(width: R.w(12)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Ketersediaan',
                              style: AppFonts.inter(
                                fontSize: R.sp(14),
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: R.h(3)),
                            Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: R.r(8),
                                  color: profile.isAvailable
                                      ? AppColors.success600
                                      : AppColors.orange700,
                                ),
                                SizedBox(width: R.w(6)),
                                Flexible(
                                  child: Text(
                                    profile.isAvailable
                                        ? 'Online • Menerima Tugas'
                                        : 'Offline • Tidak Menerima Tugas',
                                    style: AppFonts.inter(
                                      fontSize: R.sp(12),
                                      fontWeight: FontWeight.w500,
                                      color: profile.isAvailable
                                          ? AppColors.success700
                                          : AppColors.orange800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: profile.isAvailable,
                        onChanged: controller.toggleAvailability,
                        activeColor: AppColors.white,
                        activeTrackColor: AppColors.success600,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: R.h(20)),

                // --- SECTION: KEUANGAN COD ---
                Padding(
                  padding: EdgeInsets.only(left: R.w(4), bottom: R.h(8)),
                  child: Text(
                    'Keuangan COD',
                    style: AppFonts.inter(
                      fontSize: R.sp(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey600,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(R.w(16)),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(R.r(16)),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(R.r(10)),
                            decoration: BoxDecoration(
                              color: AppColors.primary50,
                              borderRadius: BorderRadius.circular(R.r(12)),
                            ),
                            child: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: AppColors.primary,
                              size: R.r(22),
                            ),
                          ),
                          SizedBox(width: R.w(12)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Uang Tunai Belum Disetor',
                                  style: AppFonts.inter(
                                    fontSize: R.sp(13),
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                SizedBox(height: R.h(2)),
                                Text(
                                  currencyFormatter
                                      .format(profile.unsettledCash),
                                  style: AppFonts.inter(
                                    fontSize: R.sp(20),
                                    fontWeight: FontWeight.bold,
                                    color: hasUnsettledCash
                                        ? AppColors.danger600
                                        : AppColors.success600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: R.h(12)),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: R.w(12),
                          vertical: R.h(8),
                        ),
                        decoration: BoxDecoration(
                          color: hasUnsettledCash
                              ? AppColors.orange50
                              : AppColors.success50,
                          borderRadius: BorderRadius.circular(R.r(8)),
                        ),
                        child: Text(
                          hasUnsettledCash
                              ? 'Harap setor uang tunai COD ke kasir toko agar saldo kembali Rp0.'
                              : 'Semua setoran kas COD sudah beres.',
                          style: AppFonts.inter(
                            fontSize: R.sp(11.5),
                            color: hasUnsettledCash
                                ? AppColors.orange800
                                : AppColors.success700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: R.h(28)),

                // --- LOGOUT BUTTON (identik Customer & Store) ---
                Obx(() => ElevatedButton(
                      onPressed: controller.isLoggingOut.value
                          ? null
                          : controller.logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger50,
                        foregroundColor: AppColors.danger,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: R.h(16)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(R.r(12)),
                        ),
                      ),
                      child: controller.isLoggingOut.value
                          ? SizedBox(
                              height: R.h(20),
                              width: R.h(20),
                              child: const CircularProgressIndicator(
                                color: AppColors.danger,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Keluar Akun',
                              style: AppFonts.inter(
                                fontSize: R.sp(14),
                                fontWeight: FontWeight.bold,
                                color: AppColors.danger,
                              ),
                            ),
                    )),
              ],
            ),
          );
        }),
      ),
    );
  }
}
