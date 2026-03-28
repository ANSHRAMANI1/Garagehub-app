import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/common_phone_field.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/services/dropdown_config_service.dart';
import 'package:image_picker/image_picker.dart';

import 'inventory_manager_vendors_controller.dart';

class InventoryManagerAddVendorScreen extends StatefulWidget {
  const InventoryManagerAddVendorScreen({super.key});

  @override
  State<InventoryManagerAddVendorScreen> createState() =>
      _InventoryManagerAddVendorScreenState();
}

class _InventoryManagerAddVendorScreenState
    extends State<InventoryManagerAddVendorScreen> {
  late final InventoryManagerVendorsController controller;
  final TextEditingController contactController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController categoriesController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();
  final List<String> selectedCategories = <String>[];
  String selectedGender = 'Male';
  XFile? selectedLogo;
  Uint8List? selectedLogoBytes;
  List<String> get categoryOptions => DropdownConfigService.to.partCategoryOptions;

  @override
  void initState() {
    super.initState();
    controller = Get.find<InventoryManagerVendorsController>();
  }

  @override
  void dispose() {
    contactController.dispose();
    vendorController.dispose();
    mobileController.dispose();
    emailController.dispose();
    addressController.dispose();
    categoriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      appBar: CommonAppBar(
        title: 'Add vendor',
        onBack: () => Get.back(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          screenWidth * 0.05,
          screenHeight * 0.02,
          screenWidth * 0.05,
          screenHeight * 0.03,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildLabel('Company logo'),
                  SizedBox(height: screenHeight * 0.012),
                  GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Container(
                      width: screenWidth * 0.4,
                      height: screenWidth * 0.32,
                      decoration: BoxDecoration(
                        color: ColorConstants.primaryBtnLightColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ColorConstants.primaryBtnMediumLightColor,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: selectedLogo != null || selectedLogoBytes != null
                            ? Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  if (selectedLogoBytes != null)
                                    Image.memory(selectedLogoBytes!, fit: BoxFit.cover)
                                  else if (!kIsWeb && selectedLogo != null)
                                    Image.file(File(selectedLogo!.path), fit: BoxFit.cover),
                                  Positioned(
                                    right: 8,
                                    bottom: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: ColorConstants.blackWithAlpha30,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Icon(
                                        Icons.edit_outlined,
                                        size: screenHeight * 0.02,
                                        color: ColorConstants.white,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : _buildUploadPlaceholder(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.018),
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildLabel('Contact person name'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: contactController,
                    hintText: 'Enter contact person name',
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _buildLabel('Vendor name'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: vendorController,
                    hintText: 'Enter vendor name',
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _buildLabel('Mobile no.'),
                  SizedBox(height: screenHeight * 0.008),
                  CommonPhoneField(
                    controller: mobileController,
                    hintText: 'Enter Mobile no.',
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _buildLabel('Email ID'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: emailController,
                    hintText: 'Enter email ID',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _buildLabel('Address'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: addressController,
                    hintText: 'Enter address',
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.018),
            _buildSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildLabel('Categories Supplied'),
                  SizedBox(height: screenHeight * 0.008),
                  AppTextField(
                    controller: categoriesController,
                    hintText: 'Select categories',
                    readOnly: true,
                    onTap: _selectCategories,
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _buildLabel('Gender'),
                  SizedBox(height: screenHeight * 0.01),
                  Row(
                    children: <Widget>[
                      _genderOption('Male'),
                      SizedBox(width: screenWidth * 0.04),
                      _genderOption('Female'),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            PrimaryActionButton(
              onPressed: _saveVendor,
              text: 'Save',
              borderRadius: 12,
              backgroundColor: ColorConstants.primaryBtnColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderOption(String value) {
    final bool isSelected = selectedGender == value;
    return GestureDetector(
      onTap: () => setState(() => selectedGender = value),
      child: Row(
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ColorConstants.primaryBtnColor, width: 1.2),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorConstants.primaryBtnColor,
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: screenWidth * 0.02),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ColorConstants.black,
        fontFamily: FontConstant.archivoMedium,
      ),
    );
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.04,
        screenHeight * 0.02,
        screenWidth * 0.04,
        screenHeight * 0.02,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorConstants.greyE8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildUploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          Icons.upload_outlined,
          size: screenHeight * 0.024,
          color: ColorConstants.grey9B,
        ),
        SizedBox(height: screenHeight * 0.008),
        Text(
          'Upload',
          style: TextStyle(
            fontSize: 13,
            color: ColorConstants.grey9B,
            fontFamily: FontConstant.archivoRegular,
          ),
        ),
      ],
    );
  }

  Future<void> _pickLogo(ImageSource source) async {
    try {
      final XFile? file = await imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (file == null) {
        return;
      }
      final Uint8List? bytes = kIsWeb ? await file.readAsBytes() : null;
      setState(() {
        selectedLogo = file;
        selectedLogoBytes = bytes;
      });
    } catch (_) {}
  }

  void _showImageSourceDialog() {
    Get.dialog<void>(
      _ImageSourceDialog(
        onGalleryTap: () async {
          Get.back<void>();
          await _pickLogo(ImageSource.gallery);
        },
        onCameraTap: () async {
          Get.back<void>();
          await _pickLogo(ImageSource.camera);
        },
      ),
      barrierDismissible: true,
      barrierColor: ColorConstants.blackWithAlpha30,
    );
  }

  Future<void> _selectCategories() async {
    final List<String> tempSelection = List<String>.from(selectedCategories);
    final List<String>? result = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  screenWidth * 0.05,
                  screenHeight * 0.02,
                  screenWidth * 0.05,
                  screenHeight * 0.03,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Categories Supplied',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoBold,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.012),
                    ...categoryOptions.map(
                      (String option) => CheckboxListTile(
                        value: tempSelection.contains(option),
                        contentPadding: EdgeInsets.zero,
                        activeColor: ColorConstants.primaryBtnColor,
                        title: Text(option),
                        onChanged: (bool? value) {
                          setModalState(() {
                            if (value == true) {
                              tempSelection.add(option);
                            } else {
                              tempSelection.remove(option);
                            }
                          });
                        },
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.012),
                    PrimaryActionButton(
                      onPressed: () => Navigator.of(context).pop(tempSelection),
                      text: 'Apply',
                      borderRadius: 12,
                      backgroundColor: ColorConstants.primaryBtnColor,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (result == null) {
      return;
    }
    setState(() {
      selectedCategories
        ..clear()
        ..addAll(result);
      categoriesController.text = selectedCategories.join(', ');
    });
  }

  Future<void> _saveVendor() async {
    if (contactController.text.trim().isEmpty ||
        vendorController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        selectedCategories.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all vendor details.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.redAccent,
        colorText: ColorConstants.white,
      );
      return;
    }
    await controller.saveVendor(
      contactPersonName: contactController.text,
      vendorName: vendorController.text,
      mobileNumber: mobileController.text,
      email: emailController.text,
      address: addressController.text,
      categories: selectedCategories,
      gender: selectedGender,
      logoFile: !kIsWeb && selectedLogo != null ? File(selectedLogo!.path) : null,
      logoBytes: selectedLogoBytes,
      logoFileName: selectedLogo?.name,
    );
    if (!mounted) {
      return;
    }
    Get.back();
    Get.snackbar(
      'Success',
      'Vendor saved successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: ColorConstants.green,
      colorText: ColorConstants.white,
    );
  }
}

class _ImageSourceDialog extends StatelessWidget {
  const _ImageSourceDialog({
    required this.onGalleryTap,
    required this.onCameraTap,
  });

  final VoidCallback onGalleryTap;
  final VoidCallback onCameraTap;

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.05,
        screenHeight * 0.02,
        screenWidth * 0.05,
        screenHeight * 0.035,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ImageSourceOptionCard(
              label: 'Gallery',
              icon: Icons.photo_library_outlined,
              onTap: onGalleryTap,
            ),
          ),
          SizedBox(width: screenWidth * 0.05),
          Expanded(
            child: _ImageSourceOptionCard(
              label: 'Camera',
              icon: Icons.photo_camera_outlined,
              onTap: onCameraTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageSourceOptionCard extends StatelessWidget {
  const _ImageSourceOptionCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.018,
        ),
        decoration: BoxDecoration(
          color: ColorConstants.primaryBtnLightColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              color: ColorConstants.primaryBtnColor,
              size: screenHeight * 0.032,
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: ColorConstants.primaryBtnColor,
                fontFamily: FontConstant.archivoMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
