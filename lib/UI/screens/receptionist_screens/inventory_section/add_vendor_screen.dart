import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:image_picker/image_picker.dart';

class AddVendorScreen extends StatefulWidget {
  const AddVendorScreen({super.key});

  @override
  State<AddVendorScreen> createState() => _AddVendorScreenState();
}

class _AddVendorScreenState extends State<AddVendorScreen> {
  final HomeReceptionistController homeController =
      Get.find<HomeReceptionistController>();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController categoriesController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final List<String> _categoryOptions = <String>[
    'Lubricants',
    'Filters',
    'Brake Parts',
    'Engine Parts',
    'Transmission',
    'Electrical',
    'Air Conditioning',
    'Suspension',
    'Tyres',
    'Battery',
    'Steering',
    'Cooling System',
    'Body Parts',
    'Accessories',
  ];

  final List<String> _selectedCategories = <String>[];
  ReceptionistInventoryItem? editingItem;
  String selectedGender = 'Male';
  XFile? selectedLogo;
  Uint8List? selectedLogoBytes;
  String existingLogoUrl = '';
  bool isSaving = false;

  bool get isEditMode => editingItem != null;

  @override
  void initState() {
    super.initState();
    _loadArguments();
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

  void _loadArguments() {
    final dynamic args = Get.arguments;
    if (args is! Map) {
      return;
    }
    final ReceptionistInventoryItem? item =
        args['item'] as ReceptionistInventoryItem?;
    if (item == null) {
      return;
    }
    editingItem = item;
    contactController.text = item.details['Contact Person'] ?? item.subtitle;
    vendorController.text = item.details['Vendor name'] ?? item.title;
    mobileController.text = item.details['Mobile no.'] ?? '';
    emailController.text = item.primaryMeta;
    addressController.text = item.details['Address'] ?? '';
    final String categories = item.details['Categories Supplied'] ?? '';
    if (categories.trim().isNotEmpty) {
      _selectedCategories
        ..clear()
        ..addAll(
          categories
              .split(',')
              .map((String value) => value.trim())
              .where((String value) => value.isNotEmpty),
        );
      categoriesController.text = _selectedCategories.join(', ');
    }
    selectedGender = item.details['Gender'] ?? 'Male';
    existingLogoUrl = item.imagePath;
  }

  Future<void> _pickLogo(ImageSource source) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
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
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to select company logo.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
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
    final List<String> tempSelection = List<String>.from(_selectedCategories);
    final List<String>? result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenHeight * 0.75),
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
                    children: [
                      Text(
                        'Categories supplied',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoBold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.012),
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          children: _categoryOptions.map((String option) {
                            final bool isSelected = tempSelection.contains(
                              option,
                            );
                            return CheckboxListTile(
                              value: isSelected,
                              contentPadding: EdgeInsets.zero,
                              activeColor: ColorConstants.black,
                              title: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ColorConstants.black,
                                  fontFamily: FontConstant.archivoRegular,
                                ),
                              ),
                              onChanged: (bool? value) {
                                setModalState(() {
                                  if (value == true) {
                                    tempSelection.add(option);
                                  } else {
                                    tempSelection.remove(option);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.012),
                      PrimaryActionButton(
                        onPressed: () => Navigator.of(context).pop(tempSelection),
                        text: 'Apply',
                        backgroundColor: ColorConstants.black,
                        textColor: ColorConstants.white,
                        borderRadius: 12,
                        height: screenHeight * 0.06,
                      ),
                    ],
                  ),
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
      _selectedCategories
        ..clear()
        ..addAll(result);
      categoriesController.text = _selectedCategories.join(', ');
    });
  }

  Future<void> _saveVendor() async {
    if (isSaving) {
      return;
    }
    if (contactController.text.trim().isEmpty ||
        vendorController.text.trim().isEmpty ||
        mobileController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        _selectedCategories.isEmpty) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.fillAllFieldsText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (emailController.text.trim().isNotEmpty &&
        !GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.enterValidEmailText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final ReceptionistInventoryItem item = await homeController.saveVendor(
        existingItem: editingItem,
        contactPersonName: contactController.text,
        vendorName: vendorController.text,
        mobileNumber: mobileController.text,
        email: emailController.text,
        address: addressController.text,
        categories: _selectedCategories,
        gender: selectedGender,
        logoUrl: existingLogoUrl,
        logoFile: kIsWeb || selectedLogo == null ? null : File(selectedLogo!.path),
        logoBytes: selectedLogoBytes,
        logoFileName: selectedLogo?.name,
      );

      if (!mounted) {
        return;
      }
      Get.back(
        result: <String, dynamic>{
          'item': item,
          'message': isEditMode
              ? 'Vendor updated successfully.'
              : 'Vendor created successfully.',
        },
      );
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to save vendor right now.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.sectionBgGrey,
      appBar: _VendorAppBar(title: isEditMode ? 'Edit vendor' : 'Add vendor'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                screenWidth * 0.03,
                screenHeight * 0.02,
                screenWidth * 0.03,
                screenHeight * 0.02,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _VendorUploadCard(
                          label: 'Company logo',
                          imagePath: selectedLogo?.path ?? existingLogoUrl,
                          imageBytes: selectedLogoBytes,
                          onTap: _showImageSourceDialog,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: _VendorField(
                          label: 'Contact person name *',
                          child: AppTextField(
                            controller: contactController,
                            hintText: 'Enter contact person name',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _VendorField(
                          label: 'Vendor name *',
                          child: AppTextField(
                            controller: vendorController,
                            hintText: 'Enter vendor name',
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: _VendorField(
                          label: 'Mobile no. *',
                          child: AppTextField(
                            controller: mobileController,
                            hintText: 'Enter mobile no.',
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _VendorField(
                          label: AppConstants.emailLabelText.tr,
                          child: AppTextField(
                            controller: emailController,
                            hintText: 'Enter email',
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: _VendorField(
                          label: '${AppConstants.addressLabelText.tr} *',
                          child: AppTextField(
                            controller: addressController,
                            hintText: 'Enter address',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _VendorField(
                          label: 'Categories supplied *',
                          child: AppTextField(
                            controller: categoriesController,
                            hintText: 'Select categories',
                            readOnly: true,
                            onTap: _selectCategories,
                            suffixIcon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: _VendorField(
                          label: AppConstants.gender.tr,
                          child: Padding(
                            padding: EdgeInsets.only(top: screenHeight * 0.008),
                            child: Row(
                              children: [
                                _GenderOption(
                                  label: 'Male',
                                  groupValue: selectedGender,
                                  onTap: () => setState(() {
                                    selectedGender = 'Male';
                                  }),
                                ),
                                SizedBox(width: screenWidth * 0.04),
                                _GenderOption(
                                  label: 'Female',
                                  groupValue: selectedGender,
                                  onTap: () => setState(() {
                                    selectedGender = 'Female';
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.03,
              screenHeight * 0.01,
              screenWidth * 0.03,
              screenHeight * 0.03,
            ),
            child: PrimaryActionButton(
              onPressed: _saveVendor,
              text: AppConstants.saveText.tr,
              backgroundColor: ColorConstants.black,
              textColor: ColorConstants.white,
              height: screenHeight * 0.065,
              borderRadius: 12,
              isLoading: isSaving,
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _VendorAppBar({required this.title});
  final String title;

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ColorConstants.backgroundColor,
      surfaceTintColor: ColorConstants.transparent,
      elevation: 3,
      shadowColor: ColorConstants.blackWithAlpha15,
      scrolledUnderElevation: 3,
      leadingWidth: screenWidth * 0.12,
      leading: Padding(
        padding: EdgeInsets.only(left: screenWidth * 0.035),
        child: CommonBackButton(onTap: Get.back),
      ),
      titleSpacing: 0,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoBold,
        ),
      ),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.search_outlined)),
        IconButton(
          onPressed: () => Get.offAllNamed(RoutesConstants.homeReceptionistScreen),
          icon: const Icon(Icons.home_outlined),
        ),
        SizedBox(width: screenWidth * 0.01),
      ],
    );
  }
}

class _VendorField extends StatelessWidget {
  const _VendorField({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        child,
      ],
    );
  }
}

class _VendorUploadCard extends StatelessWidget {
  const _VendorUploadCard({
    required this.label,
    this.imagePath = '',
    this.imageBytes,
    this.onTap,
  });

  final String label;
  final String imagePath;
  final Uint8List? imageBytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasImage = imagePath.trim().isNotEmpty || imageBytes != null;
    final bool hasRemoteImage =
        imagePath.trim().startsWith('http://') ||
        imagePath.trim().startsWith('https://');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: screenHeight * 0.135,
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorConstants.greyE8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: hasImage
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    if (imageBytes != null)
                      Image.memory(imageBytes!, fit: BoxFit.cover)
                    else if (!kIsWeb &&
                        imagePath.trim().isNotEmpty &&
                        !hasRemoteImage)
                      Image.file(File(imagePath), fit: BoxFit.cover)
                    else if (imagePath.trim().isNotEmpty)
                      Image.network(
                        imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _VendorUploadPlaceholder(label: label),
                      )
                    else
                      _VendorUploadPlaceholder(label: label),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: ColorConstants.blackWithAlpha30,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.edit_outlined,
                          color: ColorConstants.white,
                          size: screenHeight * 0.02,
                        ),
                      ),
                    ),
                  ],
                )
              : _VendorUploadPlaceholder(label: label),
        ),
      ),
    );
  }
}

class _VendorUploadPlaceholder extends StatelessWidget {
  const _VendorUploadPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: screenHeight * 0.04,
          color: ColorConstants.grey888,
        ),
        SizedBox(height: screenHeight * 0.008),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: ColorConstants.grey888,
            fontFamily: FontConstant.archivoRegular,
          ),
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.groupValue,
    required this.onTap,
  });

  final String label;
  final String groupValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = groupValue == label;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_off_outlined,
            size: 18,
            color: isSelected ? ColorConstants.black : ColorConstants.grey888,
          ),
          SizedBox(width: screenWidth * 0.01),
          Text(
            label,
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
        children: [
          Expanded(
            child: _ImageSourceOptionCard(
              label: AppConstants.galleryText.tr,
              icon: Icons.photo_library_outlined,
              onTap: onGalleryTap,
            ),
          ),
          SizedBox(width: screenWidth * 0.05),
          Expanded(
            child: _ImageSourceOptionCard(
              label: AppConstants.cameraText.tr,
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
          color: ColorConstants.greyF5,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: ColorConstants.black,
              size: screenHeight * 0.032,
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: ColorConstants.black,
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
