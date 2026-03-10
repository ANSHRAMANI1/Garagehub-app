import 'package:get/get.dart';
import 'boilerplate_controller.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// BOILERPLATE BINDING
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
///
/// Find & Replace:
///   Boilerplate → YourScreenName
///   boilerplate → yourScreenName
///
/// If this screen needs an API repository, add it here:
///   Get.lazyPut<IMyApiProvider>(() => MyApiProvider());
///   Get.lazyPut<IMyRepository>(() => MyRepository(apiProvider: Get.find()));
///   Get.put(YourController(repository: Get.find()));
///
class BoilerplateBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: Register API providers & repositories if needed
    // Get.lazyPut<IMyApiProvider>(() => MyApiProvider());
    // Get.lazyPut<IMyRepository>(() => MyRepository(apiProvider: Get.find()));

    Get.put(BoilerplateController());
  }
}
