import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../core/widgets/custom_shimmer.dart';
import '../controllers/home_controller.dart';
import '../../../routes/app_pages.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.fetchData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Stack(
              children: [
                // Background Header khas MauNyuci (selaras Customer & Store)
                Container(
                  height: R.h(220),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: const DecorationImage(
                      image: AssetImage(AppAssets.headerHome),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(R.r(32)),
                      bottomRight: Radius.circular(R.r(32)),
                    ),
                  ),
                ),

                // Lapis Konten Utama
                SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      SizedBox(height: R.h(18)),
                      _buildUnifiedSummaryCard(),
                      SizedBox(height: R.h(20)),
                      _buildTasksSheet(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Header sapaan + tombol logout (skema identik dengan Customer & Store)
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(R.w(20), R.h(12), R.w(20), 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                      'Halo, ${controller.driverName.value}!',
                      style: AppFonts.inter(
                        fontSize: R.sp(19),
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                SizedBox(height: R.h(4)),
                Text(
                  'Siap antar jemput cucian hari ini?',
                  style: AppFonts.inter(
                    fontSize: R.sp(12),
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: R.w(12)),
          GestureDetector(
            onTap: controller.logout,
            child: Container(
              padding: EdgeInsets.all(R.r(10)),
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(R.r(16)),
              ),
              child: SvgPicture.asset(
                AppAssets.iconLogout,
                width: R.r(22),
                height: R.r(22),
                colorFilter: const ColorFilter.mode(
                  AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Unified Summary Card (pola 2-bagian: atas putih + bawah ungu, identik dengan Store)
  Widget _buildUnifiedSummaryCard() {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: R.w(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(R.r(16)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.08),
              blurRadius: R.r(14),
              offset: Offset(0, R.h(6)),
            ),
          ],
        ),
        child: Column(
          children: [
            // Bagian Atas: Putih (Saldo Kas COD & Total Tugas)
            Container(
              padding: EdgeInsets.all(R.w(16)),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(R.r(16)),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saldo Kas COD',
                              style: AppFonts.inter(
                                color: AppColors.grey500,
                                fontSize: R.sp(12),
                              ),
                            ),
                            SizedBox(height: R.h(4)),
                            Obx(() {
                              if (controller.isLoading.value &&
                                  controller.lastUpdated.value.isEmpty) {
                                return CustomShimmer.box(
                                  width: R.w(110),
                                  height: R.h(22),
                                );
                              }
                              return Text(
                                currencyFormatter
                                    .format(controller.unsettledCash.value),
                                style: AppFonts.inter(
                                  fontSize: R.sp(18),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      Container(
                        width: R.w(1),
                        height: R.h(38),
                        color: AppColors.grey300,
                      ),
                      SizedBox(width: R.w(16)),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Tugas',
                              style: AppFonts.inter(
                                color: AppColors.grey500,
                                fontSize: R.sp(12),
                              ),
                            ),
                            SizedBox(height: R.h(4)),
                            Obx(() {
                              if (controller.isLoading.value &&
                                  controller.lastUpdated.value.isEmpty) {
                                return CustomShimmer.box(
                                  width: R.w(40),
                                  height: R.h(22),
                                );
                              }
                              final total = controller.pickupTasks.length +
                                  controller.deliveryTasks.length;
                              return Text(
                                '$total',
                                style: AppFonts.inter(
                                  fontSize: R.sp(18),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: R.h(14)),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      vertical: R.h(8),
                      horizontal: R.w(10),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.info50,
                      borderRadius: BorderRadius.circular(R.r(8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Obx(() => Flexible(
                              child: Text(
                                controller.lastUpdated.value.isEmpty
                                    ? 'Tarik ke bawah untuk memperbarui tugas'
                                    : 'Terakhir di-update ${controller.lastUpdated.value}',
                                style: AppFonts.inter(
                                  color: AppColors.info700,
                                  fontSize: R.sp(11.5),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )),
                        SizedBox(width: R.w(8)),
                        InkWell(
                          onTap: controller.fetchData,
                          child: Icon(
                            Icons.refresh_rounded,
                            size: R.sp(16),
                            color: AppColors.info700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bagian Bawah: Ungu (Ringkasan Jemput & Antar - bisa ditekan untuk pindah tab)
            Container(
              padding: EdgeInsets.symmetric(
                vertical: R.h(14),
                horizontal: R.w(12),
              ),
              decoration: BoxDecoration(
                color: AppColors.primary700,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(R.r(16)),
                ),
              ),
              child: Obx(() => Row(
                    children: [
                      Expanded(
                        child: _buildQuickStatCounter(
                          icon: Icons.delivery_dining_rounded,
                          label: 'Tugas Jemput',
                          count: controller.pickupTasks.length,
                          isSelected: controller.selectedTaskTab.value == 0,
                          onTap: () => controller.selectTaskTab(0),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: R.h(32),
                        color: AppColors.white.withValues(alpha: 0.2),
                      ),
                      Expanded(
                        child: _buildQuickStatCounter(
                          icon: Icons.local_shipping_outlined,
                          label: 'Tugas Antar',
                          count: controller.deliveryTasks.length,
                          isSelected: controller.selectedTaskTab.value == 1,
                          onTap: () => controller.selectTaskTab(1),
                        ),
                      ),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStatCounter({
    required IconData icon,
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(R.r(10)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: R.h(2), horizontal: R.w(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(R.r(8)),
              decoration: BoxDecoration(
                color: AppColors.white
                    .withValues(alpha: isSelected ? 0.25 : 0.12),
                borderRadius: BorderRadius.circular(R.r(10)),
              ),
              child: Icon(icon, color: AppColors.white, size: R.r(18)),
            ),
            SizedBox(width: R.w(10)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: AppFonts.inter(
                    fontSize: R.sp(16),
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                Text(
                  label,
                  style: AppFonts.inter(
                    fontSize: R.sp(11),
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Sheet putih Daftar Tugas (identik dengan pola Daftar Orderan Store & Transaksi Customer)
  Widget _buildTasksSheet(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.45,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(R.r(24)),
          topRight: Radius.circular(R.r(24)),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        R.w(20),
        R.h(20),
        R.w(20),
        R.h(28) + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daftar Tugas',
                    style: AppFonts.inter(
                      fontSize: R.sp(18),
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Obx(() {
                    final total = controller.pickupTasks.length +
                        controller.deliveryTasks.length;
                    return Text(
                      'Total antrean: $total tugas aktif',
                      style: AppFonts.inter(
                        fontSize: R.sp(12),
                        color: AppColors.grey500,
                      ),
                    );
                  }),
                ],
              ),
              Obx(() {
                if (controller.unsettledCash.value > 0) {
                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: R.w(10),
                      vertical: R.h(5),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orange50,
                      borderRadius: BorderRadius.circular(R.r(20)),
                      border: Border.all(color: AppColors.orange200),
                    ),
                    child: Text(
                      'Ada Kas COD',
                      style: AppFonts.inter(
                        fontSize: R.sp(11),
                        fontWeight: FontWeight.w600,
                        color: AppColors.orange800,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
          SizedBox(height: R.h(16)),

          // Segmented Pill Tabs
          Obx(() => Container(
                padding: EdgeInsets.all(R.r(4)),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(R.r(12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSegmentTab(
                        label: 'Tugas Jemput (${controller.pickupTasks.length})',
                        isSelected: controller.selectedTaskTab.value == 0,
                        onTap: () => controller.selectTaskTab(0),
                      ),
                    ),
                    SizedBox(width: R.w(4)),
                    Expanded(
                      child: _buildSegmentTab(
                        label: 'Tugas Antar (${controller.deliveryTasks.length})',
                        isSelected: controller.selectedTaskTab.value == 1,
                        onTap: () => controller.selectTaskTab(1),
                      ),
                    ),
                  ],
                ),
              )),
          SizedBox(height: R.h(16)),

          // Task List (tumbuh natural tanpa terpotong tinggi tetap)
          Obx(() {
            final isPickup = controller.selectedTaskTab.value == 0;
            final tasks =
                isPickup ? controller.pickupTasks : controller.deliveryTasks;

            if (controller.isLoading.value && tasks.isEmpty) {
              return CustomShimmer.listTask();
            }

            return _buildTaskList(tasks, isPickup);
          }),
        ],
      ),
    );
  }

  Widget _buildSegmentTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(vertical: R.h(10)),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(R.r(10)),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppFonts.inter(
            fontSize: R.sp(13),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList(List<dynamic> tasks, bool isPickup) {
    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: R.h(32)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AppAssets.imgEmptyTransaksi,
                width: R.r(96),
                height: R.r(96),
                fit: BoxFit.contain,
              ),
              SizedBox(height: R.h(12)),
              Text(
                'Tidak ada tugas saat ini',
                style: AppFonts.inter(
                  fontSize: R.sp(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: R.h(4)),
              Text(
                isPickup
                    ? 'Tugas jemput baru akan muncul di sini'
                    : 'Tugas antar baru akan muncul di sini',
                style: AppFonts.inter(
                  fontSize: R.sp(12),
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: tasks.length,
      separatorBuilder: (_, __) => SizedBox(height: R.h(12)),
      itemBuilder: (context, index) {
        final task = tasks[index];
        final orderId = task.orderId;
        final customerName = task.customerName;
        final address = task.address;

        return InkWell(
          onTap: () {
            if (isPickup) {
              Get.toNamed(Routes.PICKUP_DETAIL, arguments: orderId);
            } else {
              Get.toNamed(Routes.DELIVERY_DETAIL, arguments: orderId);
            }
          },
          borderRadius: BorderRadius.circular(R.r(16)),
          child: Container(
            padding: EdgeInsets.all(R.r(16)),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(R.r(16)),
              border: Border.all(color: AppColors.grey200),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: R.w(8),
                        vertical: R.h(4),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.grey100,
                        borderRadius: BorderRadius.circular(R.r(6)),
                      ),
                      child: Text(
                        '#${orderId.split('-').first.toUpperCase()}',
                        style: AppFonts.inter(
                          fontSize: R.sp(11),
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    _buildTypeBadge(isPickup),
                  ],
                ),
                SizedBox(height: R.h(12)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        customerName,
                        style: AppFonts.inter(
                          fontSize: R.sp(15),
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: R.r(20),
                      color: AppColors.grey400,
                    ),
                  ],
                ),
                SizedBox(height: R.h(8)),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: R.r(15),
                      color: AppColors.primary,
                    ),
                    SizedBox(width: R.w(4)),
                    Expanded(
                      child: Text(
                        address,
                        style: AppFonts.inter(
                          fontSize: R.sp(12),
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: R.h(10)),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: R.w(8),
                        vertical: R.h(4),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary50,
                        borderRadius: BorderRadius.circular(R.r(6)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.route_outlined,
                            size: R.r(13),
                            color: AppColors.secondary600,
                          ),
                          SizedBox(width: R.w(4)),
                          Text(
                            '${task.distanceInKm.toStringAsFixed(1)} km',
                            style: AppFonts.inter(
                              fontSize: R.sp(11.5),
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypeBadge(bool isPickup) {
    final color = isPickup ? AppColors.secondary600 : AppColors.success600;
    final bgColor = isPickup ? AppColors.secondary50 : AppColors.success50;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: R.w(10), vertical: R.h(4)),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(R.r(8)),
      ),
      child: Text(
        isPickup ? 'Jemput' : 'Antar',
        style: AppFonts.inter(
          fontSize: R.sp(11),
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
