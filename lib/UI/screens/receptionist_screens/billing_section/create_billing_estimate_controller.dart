import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/billing_estimate_model.dart';

class CreateBillingEstimateController extends GetxController {
  int currentStep = 0;

  String? selectedVehicleTypeKey;
  String? selectedFuelTypeKey;

  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final TextEditingController brandNameController = TextEditingController();
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController vehicleMakeController = TextEditingController();
  final TextEditingController yearOfManufactureController =
      TextEditingController();

  final TextEditingController laborCostController = TextEditingController();
  final TextEditingController partsCostController = TextEditingController();

  final TextEditingController partNameController = TextEditingController();
  final TextEditingController partCodeController = TextEditingController();
  final TextEditingController quantityRequiredController =
      TextEditingController();
  final TextEditingController partPriceController = TextEditingController();

  List<String> get vehicleTypeOptions => <String>[
    AppConstants.vehicleTypeSedanText,
    AppConstants.vehicleTypeSuvText,
    AppConstants.vehicleTypeHatchbackText,
  ];

  List<String> get fuelTypeOptions => <String>[
    AppConstants.fuelTypePetrolText,
    AppConstants.fuelTypeDieselText,
    AppConstants.fuelTypeElectricText,
  ];

  List<String> get stepTitleKeys => <String>[
    AppConstants.customerInformationText,
    AppConstants.vehicleInformationText,
    AppConstants.estimatedCostText,
    AppConstants.partsInformationText,
  ];

  int get totalSteps => stepTitleKeys.length;
  String get currentStepKey => stepTitleKeys[currentStep];
  String? get nextStepKey =>
      currentStep < totalSteps - 1 ? stepTitleKeys[currentStep + 1] : null;

  void onBackTap() {
    if (currentStep > 0) {
      currentStep -= 1;
      update();
      return;
    }
    Get.back<void>();
  }

  void onHomeTap() {
    Get.until((route) => route.isFirst);
  }

  void onSearchTap() {}

  void onVehicleTypeChanged(String? value) {
    selectedVehicleTypeKey = value;
    update();
  }

  void onFuelTypeChanged(String? value) {
    selectedFuelTypeKey = value;
    update();
  }

  void onContinue() {
    if (currentStep < totalSteps - 1) {
      currentStep += 1;
      update();
      return;
    }

    Get.back<BillingEstimateModel>(result: _buildEstimate());
  }

  BillingEstimateModel _buildEstimate() {
    return BillingEstimateModel(
      customerName: customerNameController.text.trim(),
      email: emailController.text.trim(),
      mobileNumber: mobileNumberController.text.trim(),
      address: addressController.text.trim(),
      brandName: brandNameController.text.trim(),
      vehicleType: selectedVehicleTypeKey?.tr ?? '',
      vehicleNumber: vehicleNumberController.text.trim(),
      fuelType: selectedFuelTypeKey?.tr ?? '',
      vehicleMake: vehicleMakeController.text.trim(),
      yearOfManufacture: yearOfManufactureController.text.trim(),
      laborCost: _parseAmount(laborCostController.text),
      partsCost: _parseAmount(partsCostController.text),
      partName: partNameController.text.trim(),
      partCode: partCodeController.text.trim(),
      quantityRequired: _parseAmount(quantityRequiredController.text),
      partPrice: _parseAmount(partPriceController.text),
      status: 'approved',
    );
  }

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  @override
  void onClose() {
    customerNameController.dispose();
    emailController.dispose();
    mobileNumberController.dispose();
    addressController.dispose();
    brandNameController.dispose();
    vehicleNumberController.dispose();
    vehicleMakeController.dispose();
    yearOfManufactureController.dispose();
    laborCostController.dispose();
    partsCostController.dispose();
    partNameController.dispose();
    partCodeController.dispose();
    quantityRequiredController.dispose();
    partPriceController.dispose();
    super.onClose();
  }
}
