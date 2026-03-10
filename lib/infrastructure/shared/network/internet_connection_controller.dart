// ignore_for_file: unrelated_type_equality_checks
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class InternetConnectionController extends GetxController {
  var isInternetConnected = true.obs;

  @override
  void onInit() {
    super.onInit();
    Connectivity().onConnectivityChanged.listen((result) {
      isInternetConnected.value = !result.contains(ConnectivityResult.none);
      update();
    });
  }
}
