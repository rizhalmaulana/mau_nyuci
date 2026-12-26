import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/utils/responsive_helper.dart';
import '../controllers/main_controller.dart';
import '../../home/views/home_view.dart';
import '../../profile/views/profile_view.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  static const _navItems = [
    _DriverNavItem(
      title: 'Beranda',
      assetIcon: AppAssets.iconHome,
      fallbackIcon: Icons.home_rounded,
    ),
    _DriverNavItem(
      title: 'Riwayat',
      assetIcon: AppAssets.iconRiwayat,
      fallbackIcon: Icons.history_rounded,
    ),
    _DriverNavItem(
      title: 'Akun',
      assetIcon: AppAssets.iconAkun,
      fallbackIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        return IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            HomeView(),
            _DriverHistoryPlaceholderView(),
            ProfileView(),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        return SafeArea(
          child: Container(
            margin: EdgeInsets.only(
              left: R.w(16),
              right: R.w(16),
              bottom: R.h(16),
              top: R.h(8),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: R.w(8),
              vertical: R.h(8),
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(R.r(32)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isSelected = controller.currentIndex.value == index;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.changePage(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? R.w(16) : R.w(12),
                      vertical: R.h(10),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(R.r(24)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          item.assetIcon,
                          width: 24,
                          height: 24,
                          errorBuilder: (_, __, ___) => Icon(
                            item.fallbackIcon,
                            size: 24,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.grey400,
                          ),
                        ),
                        if (isSelected) ...[
                          SizedBox(width: R.w(8)),
                          Text(
                            item.title,
                            style: AppFonts.inter(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: R.sp(13),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      }),
    );
  }
}

class _DriverNavItem {
  final String title;
  final String assetIcon;
  final IconData fallbackIcon;

  const _DriverNavItem({
    required this.title,
    required this.assetIcon,
    required this.fallbackIcon,
  });
}

class _DriverHistoryPlaceholderView extends StatelessWidget {
  const _DriverHistoryPlaceholderView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        title: Text(
          'Riwayat Tugas',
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
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: R.w(32)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AppAssets.imgEmptyRiwayat,
                width: R.r(120),
                height: R.r(120),
                fit: BoxFit.contain,
              ),
              SizedBox(height: R.h(16)),
              Text(
                'Riwayat Tugas Segera Hadir',
                style: AppFonts.inter(
                  fontSize: R.sp(16),
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: R.h(6)),
              Text(
                'Daftar riwayat penjemputan dan pengantaran yang telah selesai akan tampil di sini.',
                style: AppFonts.inter(
                  fontSize: R.sp(13),
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
