import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';

class CreateJobCardController extends GetxController {
  final JobCardCreationModel jobCard = JobCardCreationModel();
  final JobCardService _jobCardService = JobCardService();
  final ImagePicker _imagePicker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int currentStep = 0;
  String? selectedVehicleTypeKey;
  String? selectedFuelTypeKey;
  String? selectedServiceTypeKey;
  bool isSubmitting = false;
  File? workImageFile;
  Uint8List? workImageBytes;
  String? workImageFileName;

  List<String> get vehicleTypeOptions => [
        AppConstants.vehicleTypeSedanText,
        AppConstants.vehicleTypeSuvText,
        AppConstants.vehicleTypeHatchbackText,
      ];

  List<String> get fuelTypeOptions => [
        AppConstants.fuelTypePetrolText,
        AppConstants.fuelTypeDieselText,
        AppConstants.fuelTypeElectricText,
      ];

  List<String> get serviceTypeOptions => [
        AppConstants.serviceTypeGeneralText,
        AppConstants.serviceTypeRepairText,
        AppConstants.serviceTypeInspectionText,
      ];

  final TextEditingController customerNameController =
      TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();
  final TextEditingController mobileNumberController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final TextEditingController brandNameController = TextEditingController();
  final TextEditingController vehicleTypeController =
      TextEditingController();
  final TextEditingController vehicleNumberController =
      TextEditingController();
  final TextEditingController fuelTypeController = TextEditingController();
  final TextEditingController vehicleMakeController =
      TextEditingController();
  final TextEditingController yearOfManufactureController =
      TextEditingController();

  final TextEditingController serviceTypeController =
      TextEditingController();
  final TextEditingController customerComplaintController =
      TextEditingController();
  final TextEditingController workImageController = TextEditingController();

  final TextEditingController recommendedServiceController =
      TextEditingController();
  final TextEditingController recommendationReasonController =
      TextEditingController();

  final TextEditingController laborCostController =
      TextEditingController();
  final TextEditingController partsCostController =
      TextEditingController();

  final TextEditingController employeeIdController =
      TextEditingController();
  final FocusNode mechanicEmailFocusNode = FocusNode();
  final TextEditingController mechanicNameController =
      TextEditingController();
  final TextEditingController assignedDateTimeController =
      TextEditingController();

  final TextEditingController partNameController = TextEditingController();
  final TextEditingController partCodeController = TextEditingController();
  final TextEditingController quantityRequiredController =
      TextEditingController();
  final TextEditingController partPriceController =
      TextEditingController();

  List<CustomerSuggestion> _customerSuggestions = <CustomerSuggestion>[];
  List<MechanicSuggestion> _mechanicSuggestions = <MechanicSuggestion>[];

  List<String> get stepTitleKeys => [
        AppConstants.customerInformationText,
        AppConstants.vehicleInformationText,
        AppConstants.workRequestedDetailsText,
        AppConstants.recommendedServicesText,
        AppConstants.estimatedCostText,
        AppConstants.assignedMechanicText,
        AppConstants.partsInformationText,
      ];

  int get totalSteps => stepTitleKeys.length;

  String get currentStepKey => stepTitleKeys[currentStep];

  String? get nextStepKey =>
      currentStep < totalSteps - 1 ? stepTitleKeys[currentStep + 1] : null;

  @override
  void onInit() {
    super.onInit();
    jobCard.statusEnum = JobCardStatus.jobCardCreated;
    _loadAutocompleteData();
  }

  Future<void> _loadAutocompleteData() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> customerSnapshot =
          await _firestore
              .collection('users')
              .where('role', isEqualTo: AppConstants.customerText)
              .get();
      _customerSuggestions = customerSnapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                CustomerSuggestion.fromMap(doc.data()),
          )
          .where((CustomerSuggestion item) => item.email.isNotEmpty)
          .toList()
        ..sort(
          (CustomerSuggestion a, CustomerSuggestion b) =>
              a.email.compareTo(b.email),
        );

      final QuerySnapshot<Map<String, dynamic>> mechanicSnapshot =
          await _firestore
              .collection('users')
              .where('role', isEqualTo: AppConstants.mechanicText)
              .get();
      _mechanicSuggestions = mechanicSnapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                MechanicSuggestion.fromMap(doc.data()),
          )
          .where(
            (MechanicSuggestion item) =>
                item.email.isNotEmpty || item.employeeId.isNotEmpty,
          )
          .toList()
        ..sort(
          (MechanicSuggestion a, MechanicSuggestion b) =>
              a.primaryValue.compareTo(b.primaryValue),
        );
      update();
    } catch (e, s) {
      debugPrint('CreateJobCardController._loadAutocompleteData error: $e\n$s');
    }
  }

  Iterable<CustomerSuggestion> customerEmailOptions(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _customerSuggestions.take(8);
    }
    return _customerSuggestions.where((CustomerSuggestion item) {
      return item.email.toLowerCase().contains(normalized) ||
          item.name.toLowerCase().contains(normalized) ||
          item.mobileNumber.toLowerCase().contains(normalized);
    }).take(8);
  }

  Iterable<MechanicSuggestion> mechanicEmailOptions(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _mechanicSuggestions.take(8);
    }
    return _mechanicSuggestions.where((MechanicSuggestion item) {
      return item.email.toLowerCase().contains(normalized) ||
          item.name.toLowerCase().contains(normalized) ||
          item.employeeId.toLowerCase().contains(normalized);
    }).take(8);
  }

  void onCustomerEmailChanged(String value) {
    final String normalized = value.trim().toLowerCase();
    final CustomerSuggestion? exactMatch = _customerSuggestions.cast<CustomerSuggestion?>().firstWhere(
      (CustomerSuggestion? item) => item?.email.toLowerCase() == normalized,
      orElse: () => null,
    );
    if (exactMatch != null) {
      _applyCustomerSuggestion(exactMatch);
    }
  }

  void onCustomerSelected(CustomerSuggestion selection) {
    _applyCustomerSuggestion(selection);
    update();
  }

  void _applyCustomerSuggestion(CustomerSuggestion selection) {
    emailController.text = selection.email;
    if (selection.name.isNotEmpty) {
      customerNameController.text = selection.name;
    }
    if (selection.mobileNumber.isNotEmpty) {
      mobileNumberController.text = selection.mobileNumber;
    }
    if (selection.address.isNotEmpty) {
      addressController.text = selection.address;
    }
  }

  void onMechanicEmailChanged(String value) {
    final String normalized = value.trim().toLowerCase();
    final MechanicSuggestion? exactMatch = _mechanicSuggestions.cast<MechanicSuggestion?>().firstWhere(
      (MechanicSuggestion? item) =>
          item?.email.toLowerCase() == normalized ||
          item?.employeeId.toLowerCase() == normalized,
      orElse: () => null,
    );
    if (exactMatch != null) {
      _applyMechanicSuggestion(exactMatch);
    }
  }

  void onMechanicSelected(MechanicSuggestion selection) {
    _applyMechanicSuggestion(selection);
    update();
  }

  void _applyMechanicSuggestion(MechanicSuggestion selection) {
    employeeIdController.text =
        selection.email.isNotEmpty ? selection.email : selection.employeeId;
    if (selection.name.isNotEmpty) {
      mechanicNameController.text = selection.name;
    }
  }

  void onBackTap() {
    if (currentStep > 0) {
      currentStep -= 1;
      update();
      return;
    }

    Get.back();
  }

  void onHomeTap() {
    Get.offAllNamed(RoutesConstants.homeReceptionistScreen);
  }

  void onSearchTap() {}

  void onVehicleTypeChanged(String? value) {
    selectedVehicleTypeKey = value;
    vehicleTypeController.text = value?.tr ?? '';
    update();
  }

  void onFuelTypeChanged(String? value) {
    selectedFuelTypeKey = value;
    fuelTypeController.text = value?.tr ?? '';
    update();
  }

  void onServiceTypeChanged(String? value) {
    selectedServiceTypeKey = value;
    serviceTypeController.text = value?.tr ?? '';
    update();
  }

  Future<void> openCreateCustomer() async {
    final dynamic result = await Get.toNamed(
      RoutesConstants.createCustomerScreen,
      arguments: <String, dynamic>{
        'returnResultOnSave': true,
        'customerEmail': emailController.text.trim(),
      },
    );

    if (result is! Map) {
      return;
    }

    customerNameController.text = (result['customerName'] ?? '').toString();
    emailController.text = (result['customerEmail'] ?? '').toString();
    mobileNumberController.text = (result['mobileNumber'] ?? '').toString();
    addressController.text = (result['address'] ?? '').toString();
    onCustomerEmailChanged(emailController.text);
    await _loadAutocompleteData();
    update();
  }

  void openCreateMechanic() {
    Get.snackbar(
      'Create mechanic',
      'Mechanic account creation is not available from this screen yet because it would switch the current receptionist login. Use the signup flow separately, then return here to assign the mechanic by email.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }

  Future<void> onSelectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }

    assignedDateTimeController.text =
        "${picked.day.toString().padLeft(2, '0')}-"
        "${picked.month.toString().padLeft(2, '0')}-"
        "${picked.year}";
    update();
  }

  Future<void> pickWorkImage(ImageSource source) async {
    try {
      final XFile? selected = await _imagePicker.pickImage(source: source);
      if (selected == null) {
        return;
      }

      workImageFileName =
          selected.name.isNotEmpty ? selected.name : selected.path;
      if (kIsWeb) {
        workImageBytes = await selected.readAsBytes();
        workImageFile = null;
      } else {
        workImageFile = File(selected.path);
        workImageBytes = null;
      }
      workImageController.text =
          workImageFileName!;
      update();
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.failedUploadText.tr,
      );
    }
  }

  Future<void> onContinue() async {
    _saveCurrentStep();

    if (currentStep < totalSteps - 1) {
      currentStep += 1;
      update();
      return;
    }

    await _submitJobCard();
  }

  Future<void> _submitJobCard() async {
    if (isSubmitting) {
      return;
    }

    isSubmitting = true;
    update();

    try {
      await _jobCardService.createJobCard(
        jobCard,
        workImageFile: workImageFile,
        workImageBytes: workImageBytes,
        workImageFileName: workImageFileName,
      );
      Get.snackbar(
        AppConstants.successText.tr,
        AppConstants.jobCardSavedText.tr,
      );
      Get.offAllNamed(
        RoutesConstants.homeReceptionistScreen,
        arguments: {'openJobCard': true},
      );
    } catch (e, s) {
      debugPrint('CreateJobCardController._submitJobCard error: $e\n$s');
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.jobCardSaveFailedText.tr,
      );
    } finally {
      isSubmitting = false;
      update();
    }
  }

  void _saveCurrentStep() {
    switch (currentStep) {
      case 0:
        jobCard.customerName = customerNameController.text.trim();
        jobCard.email = emailController.text.trim();
        jobCard.mobileNumber = mobileNumberController.text.trim();
        jobCard.address = addressController.text.trim();
        break;
      case 1:
        jobCard.brandName = brandNameController.text.trim();
        jobCard.vehicleType = vehicleTypeController.text.trim();
        jobCard.vehicleNumber = vehicleNumberController.text.trim();
        jobCard.fuelType = fuelTypeController.text.trim();
        jobCard.vehicleMake = vehicleMakeController.text.trim();
        jobCard.yearOfManufacture = yearOfManufactureController.text.trim();
        break;
      case 2:
        jobCard.serviceType = serviceTypeController.text.trim();
        jobCard.customerComplaint =
            customerComplaintController.text.trim();
        jobCard.workRequestedImagePath = workImageController.text.trim();
        break;
      case 3:
        jobCard.recommendedService =
            recommendedServiceController.text.trim();
        jobCard.recommendationReason =
            recommendationReasonController.text.trim();
        break;
      case 4:
        jobCard.laborCost = laborCostController.text.trim();
        jobCard.partsCost = partsCostController.text.trim();
        break;
      case 5:
        jobCard.employeeId = employeeIdController.text.trim();
        jobCard.mechanicName = mechanicNameController.text.trim();
        jobCard.assignedDateTime =
            assignedDateTimeController.text.trim();
        break;
      case 6:
        jobCard.partName = partNameController.text.trim();
        jobCard.partCode = partCodeController.text.trim();
        jobCard.quantityRequired = quantityRequiredController.text.trim();
        jobCard.partPrice = partPriceController.text.trim();
        break;
    }
  }

  @override
  void onClose() {
    customerNameController.dispose();
    emailController.dispose();
    emailFocusNode.dispose();
    mobileNumberController.dispose();
    addressController.dispose();
    brandNameController.dispose();
    vehicleTypeController.dispose();
    vehicleNumberController.dispose();
    fuelTypeController.dispose();
    vehicleMakeController.dispose();
    yearOfManufactureController.dispose();
    serviceTypeController.dispose();
    customerComplaintController.dispose();
    workImageController.dispose();
    recommendedServiceController.dispose();
    recommendationReasonController.dispose();
    laborCostController.dispose();
    partsCostController.dispose();
    employeeIdController.dispose();
    mechanicEmailFocusNode.dispose();
    mechanicNameController.dispose();
    assignedDateTimeController.dispose();
    partNameController.dispose();
    partCodeController.dispose();
    quantityRequiredController.dispose();
    partPriceController.dispose();
    super.onClose();
  }
}

class CustomerSuggestion {
  const CustomerSuggestion({
    required this.email,
    required this.name,
    required this.mobileNumber,
    required this.address,
  });

  final String email;
  final String name;
  final String mobileNumber;
  final String address;

  factory CustomerSuggestion.fromMap(Map<String, dynamic> data) {
    return CustomerSuggestion(
      email: (data['email'] ?? '').toString().trim(),
      name: ((data['displayName'] ?? data['name']) ?? '').toString().trim(),
      mobileNumber: (data['mobileNumber'] ?? '').toString().trim(),
      address: (data['address'] ?? '').toString().trim(),
    );
  }
}

class MechanicSuggestion {
  const MechanicSuggestion({
    required this.email,
    required this.name,
    required this.employeeId,
  });

  final String email;
  final String name;
  final String employeeId;

  String get primaryValue => email.isNotEmpty ? email : employeeId;

  factory MechanicSuggestion.fromMap(Map<String, dynamic> data) {
    return MechanicSuggestion(
      email: (data['email'] ?? '').toString().trim(),
      name: ((data['displayName'] ?? data['name']) ?? '').toString().trim(),
      employeeId: (data['employeeId'] ?? '').toString().trim(),
    );
  }
}
