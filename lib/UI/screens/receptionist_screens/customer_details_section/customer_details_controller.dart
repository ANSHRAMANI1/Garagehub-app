import 'dart:async';

import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/customer_record_model.dart';
import 'package:garage_hub/infrastructure/services/customer_service.dart';

class CustomerDetailsController extends GetxController {
  late final HomeReceptionistController homeController;
  StreamSubscription<CustomerRecordModel?>? _customerSubscription;
  ReceptionistCustomerItem? customer;
  String customerId = '';
  String customerEmail = '';
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    homeController = Get.find<HomeReceptionistController>();
    final dynamic args = Get.arguments;
    if (args is Map) {
      customerId = (args['customerId'] ?? '').toString();
      customerEmail = (args['customerEmail'] ?? '').toString();
    }
    _listenCustomer();
  }

  @override
  void onClose() {
    _customerSubscription?.cancel();
    super.onClose();
  }

  void _listenCustomer() {
    if (customerId.trim().isEmpty && customerEmail.trim().isEmpty) {
      isLoading = false;
      update();
      return;
    }

    _customerSubscription?.cancel();
    final Stream<CustomerRecordModel?> stream = customerId.trim().isNotEmpty
        ? CustomerService.to.watchCustomerByDocumentId(customerId)
        : CustomerService.to.watchCustomerByEmail(customerEmail);
    _customerSubscription = stream.listen((CustomerRecordModel? record) {
      customer = record;
      isLoading = false;
      update();
    });
  }

  void onBackTap() {
    Get.back();
  }

  void onHomeTap() {
    Get.offAllNamed(RoutesConstants.homeReceptionistScreen);
  }

  void onSearchTap() {}

  void onEditTap() {
    if (customer == null) {
      return;
    }
    homeController.onEditCustomerTap(customer!);
  }

  String get formattedDateOfBirth =>
      homeController.formatCustomerBirthDate(customer?.dateOfBirth ?? '');
}
