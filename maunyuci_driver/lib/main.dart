import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:maunyuci_core/maunyuci_core.dart';
import 'app/core/utils/responsive_helper.dart';
import 'app/core/widgets/custom_snackbar.dart';
import 'app/routes/app_pages.dart';
import 'app/core/constants/app_colors.dart';
import 'app/core/constants/app_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().init();

  // SOP Notifikasi: ketuk pop-up yang membawa orderId langsung
  // redirect ke halaman detail tugas (jemput / antar).
  NotificationService.onNotificationTap = (data) async {
    final orderId = NotificationService.extractOrderId(data);
    if (orderId == null) return;
    final token = await SecureStorageHelper.getToken();
    if (token == null || token.isEmpty) {
      Get.offAllNamed(Routes.LOGIN);
      return;
    }
    if (data['taskType']?.toString().toLowerCase() == 'delivery') {
      Get.toNamed(Routes.DELIVERY_DETAIL, arguments: orderId);
    } else {
      Get.toNamed(Routes.PICKUP_DETAIL, arguments: orderId);
    }
  };

  // Setup global 401 unauthorized redirect to login (selaras Customer & Store)
  bool isRedirecting = false;
  ApiClient.onUnauthorized = () {
    if (isRedirecting) return;
    if (Get.currentRoute == Routes.LOGIN) return;
    isRedirecting = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.offAllNamed(Routes.LOGIN);
      CustomSnackbar.showError(
        'Sesi Berakhir',
        'Sesi Anda telah berakhir. Silakan masuk kembali.',
      );
    });

    Future.delayed(const Duration(seconds: 2), () {
      isRedirecting = false;
    });
  };

  runApp(
    GetMaterialApp(
      title: "MauNyuci Driver",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primary,
        textTheme: AppFonts.interTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.textPrimary,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      builder: (context, child) {
        R.init(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(0.9),
          ),
          child: child!,
        );
      },
      debugShowCheckedModeBanner: false,
    ),
  );
}
