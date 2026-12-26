import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../../data/providers/driver_provider.dart';
import 'package:maunyuci_core/maunyuci_core.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ApiClientNetwork>(() => ApiClientNetwork(), fenix: true);
    Get.lazyPut<DriverProvider>(() => DriverProvider(Get.find<ApiClientNetwork>()), fenix: true);
    
    Get.put(MainController());
    Get.lazyPut<HomeController>(() => HomeController(Get.find<DriverProvider>()));
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find<DriverProvider>()));
  }
}
