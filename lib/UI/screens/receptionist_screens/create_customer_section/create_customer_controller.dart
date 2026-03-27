import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/services/cloudinary_client.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreateCustomerController extends GetxController {
  CreateCustomerController({
    CloudinaryClient? cloudinaryClient,
    ImagePicker? imagePicker,
  })  : _cloudinaryClient = cloudinaryClient ?? CloudinaryClient(),
        _imagePicker = imagePicker ?? ImagePicker();

  late final HomeReceptionistController homeController;
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  final CloudinaryClient _cloudinaryClient;
  final ImagePicker _imagePicker;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController alternateMobileNumberController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();

  DateTime? selectedDate;
  String customerId = '';
  String existingEmail = '';
  bool isEditMode = false;
  bool returnResultOnSave = false;
  bool isSaving = false;
  bool isUploadingPhoto = false;
  String selectedGender = AppConstants.maleText.tr;
  XFile? profileImageFile;
  Uint8List? profileImageBytes;
  String profileImageUrl = '';

  @override
  void onInit() {
    super.onInit();
    homeController = Get.find<HomeReceptionistController>();
    _loadArguments();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    mobileNumberController.dispose();
    alternateMobileNumberController.dispose();
    addressController.dispose();
    dateOfBirthController.dispose();
    super.onClose();
  }

  void onBackTap() {
    Get.back();
  }

  void onHomeTap() {
    Get.offAllNamed(RoutesConstants.homeReceptionistScreen);
  }

  Future<void> _loadArguments() async {
    final dynamic args = Get.arguments;
    if (args is! Map) {
      return;
    }

    customerId = (args['customerId'] ?? '').toString();
    final String customerEmail = (args['customerEmail'] ?? '').toString();
    isEditMode = args['isEdit'] == true;
    returnResultOnSave = args['returnResultOnSave'] == true;
    existingEmail = customerEmail;

    if (customerId.trim().isEmpty && customerEmail.trim().isEmpty) {
      update();
      return;
    }

    final ReceptionistCustomerItem? customer = customerId.trim().isNotEmpty
        ? await homeController.findCustomerByDocumentId(customerId)
        : await homeController.findCustomerByEmail(customerEmail);
    if (customer == null) {
      update();
      return;
    }

    nameController.text = customer.name;
    emailController.text = customer.email;
    mobileNumberController.text = customer.mobileNumber;
    alternateMobileNumberController.text = customer.alternateMobileNumber;
    addressController.text = customer.address;
    dateOfBirthController.text = customer.dateOfBirth;
    selectedGender = customer.gender.isEmpty
        ? AppConstants.maleText.tr
        : customer.gender;
    selectedDate = _parseDate(customer.dateOfBirth);
    profileImageUrl = customer.photoUrl;
    update();
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year, now.month, now.day),
    );

    if (pickedDate == null) {
      return;
    }

    selectedDate = pickedDate;
    dateOfBirthController.text = _dateFormat.format(selectedDate!);
    update();
  }

  void selectGender(String value) {
    selectedGender = value;
    update();
  }

  Future<void> pickProfileImage() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (file == null) {
        return;
      }

      profileImageFile = file;
      profileImageBytes = await file.readAsBytes();
      update();
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to pick profile image.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> onSaveTap() async {
    if (isSaving) {
      return;
    }

    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        mobileNumberController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.fillAllFieldsText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.enterValidEmailText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final bool isDuplicateEmail = await homeController.isDuplicateCustomerEmail(
      email: emailController.text.trim(),
      currentDocumentId: customerId,
    );
    if (isDuplicateEmail) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.customerEmailAlreadyExistsText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSaving = true;
    update();

    try {
      String nextPhotoUrl = profileImageUrl;

      if (profileImageFile != null) {
        isUploadingPhoto = true;
        update();

        final CloudinaryUploadResult imageUpload =
            await _cloudinaryClient.uploadImageBytes(
          profileImageBytes ?? await profileImageFile!.readAsBytes(),
          fileName: profileImageFile!.name,
          folderPath: 'garage_hub/customer_profiles',
          publicId: emailController.text.trim().toLowerCase().replaceAll(
                RegExp(r'[^a-z0-9]'),
                '_',
              ),
        );
        nextPhotoUrl = imageUpload.secureUrl;
        profileImageUrl = nextPhotoUrl;
        isUploadingPhoto = false;
      }

      final ReceptionistCustomerItem customer = await homeController.saveCustomer(
        documentId: customerId,
        previousEmail: existingEmail,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        mobileNumber: mobileNumberController.text.trim(),
        alternateMobileNumber: alternateMobileNumberController.text.trim(),
        address: addressController.text.trim(),
        dateOfBirth: dateOfBirthController.text.trim(),
        gender: selectedGender,
        photoUrl: nextPhotoUrl,
      );

      Get.snackbar(
        AppConstants.successText.tr,
        AppConstants.customerSavedText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );

      if (returnResultOnSave) {
        Get.back(
          result: <String, dynamic>{
            'customerId': customer.documentId,
            'customerEmail': customer.email,
            'customerName': customer.name,
            'mobileNumber': customer.mobileNumber,
            'address': customer.address,
          },
        );
        return;
      }

      Get.offNamed(
        RoutesConstants.customerDetailsScreen,
        arguments: <String, dynamic>{
          'customerId': customer.documentId,
          'customerEmail': customer.email,
        },
      );
    } catch (e) {
      Get.snackbar(
        AppConstants.errorText.tr,
        e is StateError
            ? e.message.toString()
            : 'Unable to save customer.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploadingPhoto = false;
      isSaving = false;
      update();
    }
  }

  DateTime? _parseDate(String value) {
    if (value.trim().isEmpty) {
      return null;
    }
    try {
      return _dateFormat.parse(value.trim());
    } catch (_) {
      return null;
    }
  }
}
