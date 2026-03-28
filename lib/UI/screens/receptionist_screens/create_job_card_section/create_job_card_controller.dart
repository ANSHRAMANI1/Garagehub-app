import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/dropdown_config_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/dropdown_config_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';

class CreateJobCardController extends GetxController {
  final JobCardCreationModel jobCard = JobCardCreationModel();
  final JobCardService _jobCardService = JobCardService();
  final DropdownConfigService _dropdownConfigService = DropdownConfigService.to;
  final ImagePicker _imagePicker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<DropdownConfigModel>? _dropdownConfigSubscription;

  int currentStep = 0;
  String? selectedVehicleTypeKey;
  String? selectedFuelTypeKey;
  String? selectedServiceTypeKey;
  bool isSubmitting = false;
  final Map<String, String> fieldErrors = <String, String>{};
  final List<File> workImageFiles = <File>[];
  final List<Uint8List> workImageBytesList = <Uint8List>[];
  final List<String> workImageFileNames = <String>[];

  List<String> get vehicleTypeOptions => _dropdownConfigService.vehicleTypeOptions;

  List<String> get fuelTypeOptions => _dropdownConfigService.fuelTypeOptions;

  List<String> get serviceTypeOptions => _dropdownConfigService.serviceTypeOptions;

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

  final FocusNode partNameFocusNode = FocusNode();
  final TextEditingController partNameController = TextEditingController();
  final FocusNode partCodeFocusNode = FocusNode();
  final TextEditingController partCodeController = TextEditingController();
  final TextEditingController quantityRequiredController =
      TextEditingController();
  final TextEditingController partPriceController =
      TextEditingController();

  List<CustomerSuggestion> _customerSuggestions = <CustomerSuggestion>[];
  List<MechanicSuggestion> _mechanicSuggestions = <MechanicSuggestion>[];
  List<PartSuggestion> _partSuggestions = <PartSuggestion>[];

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
    _dropdownConfigSubscription = _dropdownConfigService.watchConfig().listen((
      DropdownConfigModel _,
    ) {
      update();
    });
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

      final QuerySnapshot<Map<String, dynamic>> partSnapshot =
          await _firestore.collection('inventory_parts').get();
      _partSuggestions = partSnapshot.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                PartSuggestion.fromMap(doc.data()),
          )
          .where(
            (PartSuggestion item) =>
                item.partName.isNotEmpty || item.code.isNotEmpty,
          )
          .toList()
        ..sort(
          (PartSuggestion a, PartSuggestion b) =>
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

  Iterable<PartSuggestion> partNameOptions(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _partSuggestions.take(8);
    }
    return _partSuggestions.where((PartSuggestion item) {
      return item.partName.toLowerCase().contains(normalized) ||
          item.code.toLowerCase().contains(normalized) ||
          item.vendorName.toLowerCase().contains(normalized);
    }).take(8);
  }

  Iterable<PartSuggestion> partCodeOptions(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _partSuggestions.take(8);
    }
    return _partSuggestions.where((PartSuggestion item) {
      return item.code.toLowerCase().contains(normalized) ||
          item.partName.toLowerCase().contains(normalized) ||
          item.vendorName.toLowerCase().contains(normalized);
    }).take(8);
  }

  void onCustomerEmailChanged(String value) {
    clearFieldError('customerEmail');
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
    clearFieldError('customerEmail');
    clearFieldError('customerName');
    clearFieldError('mobileNumber');
    clearFieldError('address');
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
    clearFieldError('employeeId');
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
    clearFieldError('employeeId');
    clearFieldError('mechanicName');
    update();
  }

  void _applyMechanicSuggestion(MechanicSuggestion selection) {
    employeeIdController.text =
        selection.email.isNotEmpty ? selection.email : selection.employeeId;
    if (selection.name.isNotEmpty) {
      mechanicNameController.text = selection.name;
    }
  }

  void onPartNameChanged(String value) {
    clearFieldError('partName');
    clearFieldError('partCode');
    final String normalized = value.trim().toLowerCase();
    final PartSuggestion? exactMatch = _partSuggestions
        .cast<PartSuggestion?>()
        .firstWhere(
          (PartSuggestion? item) =>
              item?.partName.toLowerCase() == normalized ||
              item?.code.toLowerCase() == normalized,
          orElse: () => null,
        );
    if (exactMatch != null) {
      _applyPartSuggestion(exactMatch);
    }
  }

  void onPartCodeChanged(String value) {
    clearFieldError('partCode');
    clearFieldError('partName');
    final String normalized = value.trim().toLowerCase();
    final PartSuggestion? exactMatch = _partSuggestions
        .cast<PartSuggestion?>()
        .firstWhere(
          (PartSuggestion? item) =>
              item?.code.toLowerCase() == normalized ||
              item?.partName.toLowerCase() == normalized,
          orElse: () => null,
        );
    if (exactMatch != null) {
      _applyPartSuggestion(exactMatch);
    }
  }

  void onPartSelected(PartSuggestion selection) {
    _applyPartSuggestion(selection);
    clearFieldError('partName');
    clearFieldError('partCode');
    clearFieldError('partPrice');
    update();
  }

  void _applyPartSuggestion(PartSuggestion selection) {
    if (selection.partName.isNotEmpty) {
      partNameController.text = selection.partName;
    }
    if (selection.code.isNotEmpty) {
      partCodeController.text = selection.code;
    }
    if (selection.price > 0) {
      partPriceController.text = selection.price.toString();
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
    vehicleTypeController.text = value ?? '';
    clearFieldError('vehicleType');
    update();
  }

  void onFuelTypeChanged(String? value) {
    selectedFuelTypeKey = value;
    fuelTypeController.text = value ?? '';
    clearFieldError('fuelType');
    update();
  }

  void onServiceTypeChanged(String? value) {
    selectedServiceTypeKey = value;
    serviceTypeController.text = value ?? '';
    clearFieldError('serviceType');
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

  Future<void> openCreatePart() async {
    final dynamic result = await Get.toNamed(RoutesConstants.addPartScreen);
    ReceptionistInventoryItem? item;
    if (result is ReceptionistInventoryItem) {
      item = result;
    } else if (result is Map && result['item'] is ReceptionistInventoryItem) {
      item = result['item'] as ReceptionistInventoryItem;
    }

    if (item == null) {
      return;
    }

    partNameController.text = item.details['Part name'] ?? item.title;
    partCodeController.text = item.code;
    partPriceController.text = item.amount > 0
        ? item.amount.toString()
        : item.details['Price']?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    clearFieldError('partName');
    clearFieldError('partCode');
    clearFieldError('partPrice');
    await _loadAutocompleteData();
    update();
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
    clearFieldError('assignedDateTime');
    update();
  }

  Future<void> pickWorkImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final List<XFile> selectedImages = await _imagePicker.pickMultiImage();
        if (selectedImages.isEmpty) {
          return;
        }
        for (final XFile selected in selectedImages) {
          await _addWorkImage(selected);
        }
      } else {
        final XFile? selected = await _imagePicker.pickImage(source: source);
        if (selected == null) {
          return;
        }
        await _addWorkImage(selected);
      }
      update();
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.failedUploadText.tr,
      );
    }
  }

  Future<void> _addWorkImage(XFile selected) async {
    final String fileName = selected.name.isNotEmpty ? selected.name : selected.path;
    workImageFileNames.add(fileName);
    if (kIsWeb) {
      workImageBytesList.add(await selected.readAsBytes());
    } else {
      workImageFiles.add(File(selected.path));
    }
    workImageController.text = workImageFileNames.join(', ');
  }

  Future<void> onContinue() async {
    if (!_validateCurrentStep()) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Please fix the highlighted fields before continuing.',
        snackPosition: SnackPosition.BOTTOM,
      );
      update();
      return;
    }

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

    if (!_validateAllSteps()) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Please complete the required job card details before saving.',
        snackPosition: SnackPosition.BOTTOM,
      );
      update();
      return;
    }

    isSubmitting = true;
    update();

    try {
      await _jobCardService.createJobCard(
        jobCard,
        workImageFiles: workImageFiles,
        workImageBytesList: workImageBytesList,
        workImageFileNames: workImageFileNames,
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
        jobCard.workRequestedImageUrls = <String>[];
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

  String? errorFor(String fieldKey) => fieldErrors[fieldKey];

  void clearFieldError(String fieldKey) {
    if (fieldErrors.remove(fieldKey) != null) {
      update();
    }
  }

  bool _validateCurrentStep() {
    fieldErrors.removeWhere(
      (String key, String value) => _fieldBelongsToStep(key, currentStep),
    );

    switch (currentStep) {
      case 0:
        return _validateCustomerStep();
      case 1:
        return _validateVehicleStep();
      case 2:
        return _validateWorkRequestedStep();
      case 3:
        return _validateRecommendationStep();
      case 4:
        return _validateCostStep();
      case 5:
        return _validateMechanicStep();
      case 6:
        return _validatePartsStep();
      default:
        return true;
    }
  }

  bool _validateAllSteps() {
    fieldErrors.clear();
    final bool isValid = _validateCustomerStep() &&
        _validateVehicleStep() &&
        _validateWorkRequestedStep() &&
        _validateRecommendationStep() &&
        _validateCostStep() &&
        _validateMechanicStep() &&
        _validatePartsStep();
    return isValid;
  }

  bool _validateCustomerStep() {
    bool isValid = true;
    if (customerNameController.text.trim().isEmpty) {
      fieldErrors['customerName'] = 'Customer name is required.';
      isValid = false;
    }

    final String email = emailController.text.trim();
    if (email.isEmpty) {
      fieldErrors['customerEmail'] = 'Customer email is required.';
      isValid = false;
    } else if (!GetUtils.isEmail(email)) {
      fieldErrors['customerEmail'] = 'Enter a valid email address.';
      isValid = false;
    }

    final String mobile = _digitsOnly(mobileNumberController.text);
    if (mobile.isEmpty) {
      fieldErrors['mobileNumber'] = 'Mobile number is required.';
      isValid = false;
    } else if (mobile.length < 10) {
      fieldErrors['mobileNumber'] = 'Enter a valid mobile number.';
      isValid = false;
    }

    if (addressController.text.trim().isEmpty) {
      fieldErrors['address'] = 'Address is required.';
      isValid = false;
    }
    return isValid;
  }

  bool _validateVehicleStep() {
    bool isValid = true;
    if (brandNameController.text.trim().isEmpty) {
      fieldErrors['brandName'] = 'Brand name is required.';
      isValid = false;
    }
    if (vehicleTypeController.text.trim().isEmpty) {
      fieldErrors['vehicleType'] = 'Vehicle type is required.';
      isValid = false;
    }
    if (vehicleNumberController.text.trim().isEmpty) {
      fieldErrors['vehicleNumber'] = 'Vehicle number is required.';
      isValid = false;
    }
    if (fuelTypeController.text.trim().isEmpty) {
      fieldErrors['fuelType'] = 'Fuel type is required.';
      isValid = false;
    }
    if (vehicleMakeController.text.trim().isEmpty) {
      fieldErrors['vehicleMake'] = 'Vehicle make is required.';
      isValid = false;
    }

    final String year = yearOfManufactureController.text.trim();
    final int currentYear = DateTime.now().year;
    final int? parsedYear = int.tryParse(year);
    if (year.isEmpty) {
      fieldErrors['yearOfManufacture'] = 'Year of manufacture is required.';
      isValid = false;
    } else if (parsedYear == null || year.length != 4) {
      fieldErrors['yearOfManufacture'] = 'Enter a valid 4-digit year.';
      isValid = false;
    } else if (parsedYear < 1900 || parsedYear > currentYear + 1) {
      fieldErrors['yearOfManufacture'] =
          'Year of manufacture looks invalid.';
      isValid = false;
    }
    return isValid;
  }

  bool _validateWorkRequestedStep() {
    bool isValid = true;
    if (serviceTypeController.text.trim().isEmpty) {
      fieldErrors['serviceType'] = 'Service type is required.';
      isValid = false;
    }
    if (customerComplaintController.text.trim().isEmpty) {
      fieldErrors['customerComplaint'] =
          'Customer complaint is required.';
      isValid = false;
    }
    return isValid;
  }

  bool _validateRecommendationStep() {
    final String recommendedService = recommendedServiceController.text.trim();
    final String recommendationReason =
        recommendationReasonController.text.trim();
    bool isValid = true;

    if (recommendedService.isNotEmpty && recommendationReason.isEmpty) {
      fieldErrors['recommendationReason'] =
          'Add a reason for the recommended service.';
      isValid = false;
    }
    if (recommendationReason.isNotEmpty && recommendedService.isEmpty) {
      fieldErrors['recommendedService'] = 'Recommended service is required.';
      isValid = false;
    }
    return isValid;
  }

  bool _validateCostStep() {
    bool isValid = true;
    isValid = _validateCurrencyField(
          fieldKey: 'laborCost',
          controller: laborCostController,
          label: 'Labor cost',
          required: true,
        ) &&
        isValid;
    isValid = _validateCurrencyField(
          fieldKey: 'partsCost',
          controller: partsCostController,
          label: 'Parts cost',
          required: true,
        ) &&
        isValid;
    return isValid;
  }

  bool _validateMechanicStep() {
    bool isValid = true;
    final String mechanicValue = employeeIdController.text.trim();
    if (mechanicValue.isEmpty) {
      fieldErrors['employeeId'] = 'Assigned mechanic is required.';
      isValid = false;
    }
    if (mechanicNameController.text.trim().isEmpty) {
      fieldErrors['mechanicName'] = 'Mechanic name is required.';
      isValid = false;
    }
    if (assignedDateTimeController.text.trim().isEmpty) {
      fieldErrors['assignedDateTime'] = 'Assigned date is required.';
      isValid = false;
    }
    return isValid;
  }

  bool _validatePartsStep() {
    final String partName = partNameController.text.trim();
    final String partCode = partCodeController.text.trim();
    final String quantity = quantityRequiredController.text.trim();
    final String price = partPriceController.text.trim();
    final bool hasAnyValue = partName.isNotEmpty ||
        partCode.isNotEmpty ||
        quantity.isNotEmpty ||
        price.isNotEmpty;

    if (!hasAnyValue) {
      return true;
    }

    bool isValid = true;
    if (partName.isEmpty) {
      fieldErrors['partName'] = 'Part name is required.';
      isValid = false;
    }
    if (partCode.isEmpty) {
      fieldErrors['partCode'] = 'Part code is required.';
      isValid = false;
    }

    final int? quantityValue = int.tryParse(quantity);
    if (quantity.isEmpty) {
      fieldErrors['quantityRequired'] = 'Quantity is required.';
      isValid = false;
    } else if (quantityValue == null || quantityValue <= 0) {
      fieldErrors['quantityRequired'] = 'Enter a valid quantity.';
      isValid = false;
    }

    isValid = _validateCurrencyField(
          fieldKey: 'partPrice',
          controller: partPriceController,
          label: 'Part price',
          required: true,
        ) &&
        isValid;
    return isValid;
  }

  bool _validateCurrencyField({
    required String fieldKey,
    required TextEditingController controller,
    required String label,
    required bool required,
  }) {
    final String value = controller.text.trim();
    if (value.isEmpty) {
      if (required) {
        fieldErrors[fieldKey] = '$label is required.';
        return false;
      }
      return true;
    }

    final double? parsedValue = double.tryParse(value);
    if (parsedValue == null || parsedValue < 0) {
      fieldErrors[fieldKey] = 'Enter a valid $label.';
      return false;
    }
    return true;
  }

  bool _fieldBelongsToStep(String fieldKey, int step) {
    switch (step) {
      case 0:
        return <String>{
          'customerName',
          'customerEmail',
          'mobileNumber',
          'address',
        }.contains(fieldKey);
      case 1:
        return <String>{
          'brandName',
          'vehicleType',
          'vehicleNumber',
          'fuelType',
          'vehicleMake',
          'yearOfManufacture',
        }.contains(fieldKey);
      case 2:
        return <String>{'serviceType', 'customerComplaint'}.contains(fieldKey);
      case 3:
        return <String>{
          'recommendedService',
          'recommendationReason',
        }.contains(fieldKey);
      case 4:
        return <String>{'laborCost', 'partsCost'}.contains(fieldKey);
      case 5:
        return <String>{
          'employeeId',
          'mechanicName',
          'assignedDateTime',
        }.contains(fieldKey);
      case 6:
        return <String>{
          'partName',
          'partCode',
          'quantityRequired',
          'partPrice',
        }.contains(fieldKey);
      default:
        return false;
    }
  }

  String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  @override
  void onClose() {
    _dropdownConfigSubscription?.cancel();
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
    partNameFocusNode.dispose();
    partNameController.dispose();
    partCodeFocusNode.dispose();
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

class PartSuggestion {
  const PartSuggestion({
    required this.code,
    required this.partName,
    required this.vendorName,
    required this.price,
    required this.stockQuantity,
  });

  final String code;
  final String partName;
  final String vendorName;
  final int price;
  final int stockQuantity;

  String get primaryValue => partName.isNotEmpty ? partName : code;

  factory PartSuggestion.fromMap(Map<String, dynamic> data) {
    return PartSuggestion(
      code: (data['code'] ?? '').toString().trim(),
      partName: (data['partName'] ?? '').toString().trim(),
      vendorName: (data['vendorName'] ?? '').toString().trim(),
      price: _readInt(data['price']),
      stockQuantity: _readInt(data['stockQuantity']),
    );
  }
}

int _readInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
