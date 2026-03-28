import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
import 'package:garage_hub/infrastructure/services/dropdown_config_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AddPartScreen extends StatefulWidget {
  const AddPartScreen({super.key});

  @override
  State<AddPartScreen> createState() => _AddPartScreenState();
}

class _AddPartScreenState extends State<AddPartScreen> {
  final HomeReceptionistController homeController =
      Get.find<HomeReceptionistController>();
  final ImagePicker _imagePicker = ImagePicker();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  final TextEditingController partNameController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController manufacturerController = TextEditingController();
  final TextEditingController warrantyController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController stockController = TextEditingController();

  ReceptionistInventoryItem? editingItem;
  XFile? selectedImage;
  Uint8List? selectedImageBytes;
  String existingImagePath = '';
  bool isSaving = false;

  bool get isEditMode => editingItem != null;
  List<String> get _categoryOptions =>
      DropdownConfigService.to.partCategoryOptions;
  List<String> get _manufacturerOptions =>
      DropdownConfigService.to.manufacturerOptions;

  ReceptionistInventoryItem? _resultItem(dynamic result) {
    if (result is ReceptionistInventoryItem) {
      return result;
    }
    if (result is Map && result['item'] is ReceptionistInventoryItem) {
      return result['item'] as ReceptionistInventoryItem;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadArguments();
    if (dateController.text.trim().isEmpty) {
      dateController.text = _dateFormat.format(DateTime.now());
    }
  }

  @override
  void dispose() {
    partNameController.dispose();
    categoryController.dispose();
    vendorController.dispose();
    priceController.dispose();
    manufacturerController.dispose();
    warrantyController.dispose();
    dateController.dispose();
    stockController.dispose();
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
    existingImagePath = item.imagePath;
    partNameController.text = item.details['Part name'] ?? item.title;
    categoryController.text = item.details['Category'] ?? '';
    vendorController.text = item.details['Vendor'] ?? item.subtitle;
    priceController.text = _digitsOnly(item.details['Price'] ?? '');
    manufacturerController.text = item.details['Manufacturer name'] ?? '';
    warrantyController.text = item.details['Warranty'] ?? '';
    dateController.text = item.details['Date'] ?? item.date;
    stockController.text = _digitsOnly(item.details['Stock'] ?? item.primaryMeta);
  }

  Future<void> _pickImage(ImageSource source) async {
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
        selectedImage = file;
        selectedImageBytes = bytes;
      });
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to select part image.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showImageSourceDialog() {
    Get.dialog<void>(
      _ImageSourceDialog(
        onGalleryTap: () async {
          Get.back<void>();
          await _pickImage(ImageSource.gallery);
        },
        onCameraTap: () async {
          Get.back<void>();
          await _pickImage(ImageSource.camera);
        },
      ),
      barrierDismissible: true,
      barrierColor: ColorConstants.blackWithAlpha30,
    );
  }

  String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  int _stockValue() {
    return int.tryParse(_digitsOnly(stockController.text)) ?? 0;
  }

  void _updateStockValue(int value) {
    setState(() {
      stockController.text = value.clamp(0, 999999).toString();
    });
  }

  void _increaseStock() {
    _updateStockValue(_stockValue() + 1);
  }

  void _decreaseStock() {
    if (_stockValue() <= 0) {
      return;
    }
    _updateStockValue(_stockValue() - 1);
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      dateController.text = _dateFormat.format(picked);
    });
  }

  Future<void> _selectCategory() async {
    final String? selected = await _showOptionSheet(
      title: 'Category',
      options: _categoryOptions,
    );
    if (selected == null) {
      return;
    }
    setState(() {
      categoryController.text = selected;
    });
  }

  Future<void> _selectManufacturer() async {
    final String? selected = await _showOptionSheet(
      title: 'Manufacturer',
      options: _manufacturerOptions,
    );
    if (selected == null) {
      return;
    }
    setState(() {
      manufacturerController.text = selected;
    });
  }

  Future<void> _selectVendor() async {
    final List<String> vendors = homeController.availableVendorNames();
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * 0.7),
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
                    'Select vendor',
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
                      children: [
                        if (vendors.isEmpty)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: screenHeight * 0.012,
                            ),
                            child: Text(
                              'No vendors available yet. Add one first.',
                              style: TextStyle(
                                fontSize: 14,
                                color: ColorConstants.grey888,
                                fontFamily: FontConstant.archivoRegular,
                              ),
                            ),
                          ),
                        ...vendors.map((String vendor) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(vendor),
                            onTap: () => Navigator.of(context).pop(vendor),
                          );
                        }),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.add_circle_outline),
                          title: const Text('Add new vendor'),
                          onTap: () => Navigator.of(context).pop('__add_vendor__'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (selected == null) {
      return;
    }
    if (selected == '__add_vendor__') {
      final dynamic result = await Get.toNamed(RoutesConstants.addVendorScreen);
      final ReceptionistInventoryItem? item = _resultItem(result);
      if (item != null) {
        setState(() {
          vendorController.text = item.title;
        });
      }
      return;
    }
    setState(() {
      vendorController.text = selected;
    });
  }

  Future<String?> _showOptionSheet({
    required String title,
    required List<String> options,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * 0.7),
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
                    'Select $title',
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
                      children: options.map((String option) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(option),
                          onTap: () => Navigator.of(context).pop(option),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _savePart() async {
    if (isSaving) {
      return;
    }
    if (partNameController.text.trim().isEmpty ||
        categoryController.text.trim().isEmpty ||
        vendorController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty ||
        dateController.text.trim().isEmpty) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.fillAllFieldsText.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final ReceptionistInventoryItem item = await homeController.savePart(
        existingItem: editingItem,
        date: dateController.text,
        partName: partNameController.text,
        category: categoryController.text,
        vendorName: vendorController.text,
        stock: stockController.text.trim(),
        price: priceController.text,
        manufacturerName: manufacturerController.text,
        warranty: warrantyController.text,
        imagePath: existingImagePath,
        imageFile: kIsWeb || selectedImage == null ? null : File(selectedImage!.path),
        imageBytes: selectedImageBytes,
        imageFileName: selectedImage?.name,
      );

      if (!mounted) {
        return;
      }
      Get.back(
        result: <String, dynamic>{
          'item': item,
          'message': isEditMode
              ? 'Part updated successfully.'
              : 'Part created successfully.',
        },
      );
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to save part right now.',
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
      backgroundColor: ColorConstants.backgroundColor,
      appBar: CommonAppBar(
        title: isEditMode ? 'Edit part' : 'Add part',
        onBack: Get.back,
        toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
        toolbarContentPadding: EdgeInsets.only(top: screenHeight * 0.012),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                screenWidth * 0.05,
                screenHeight * 0.01,
                screenWidth * 0.05,
                screenHeight * 0.02,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _UploadCard(
                          label: 'Part Image',
                          imagePath: selectedImage?.path ?? existingImagePath,
                          imageBytes: selectedImageBytes,
                          onTap: _showImageSourceDialog,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: _FieldBlock(
                          label: 'Date *',
                          child: AppTextField(
                            controller: dateController,
                            hintText: 'Select date',
                            readOnly: true,
                            onTap: _pickDate,
                            suffixIcon: const Icon(Icons.calendar_today_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _FieldBlock(
                          label: 'Part name *',
                          child: AppTextField(
                            controller: partNameController,
                            hintText: 'Enter part name',
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: _FieldBlock(
                          label: 'Category *',
                          child: AppTextField(
                            controller: categoryController,
                            hintText: 'Select category',
                            readOnly: true,
                            onTap: _selectCategory,
                            suffixIcon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _FieldBlock(
                          label: 'Vendor *',
                          child: AppTextField(
                            controller: vendorController,
                            hintText: 'Select vendor',
                            readOnly: true,
                            onTap: _selectVendor,
                            suffixIcon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: _FieldBlock(
                          label: 'Price *',
                          child: AppTextField(
                            controller: priceController,
                            hintText: 'Enter price',
                            keyboardType: TextInputType.number,
                            prefixText: '${AppConstants.currencySymbol.tr} ',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _FieldBlock(
                          label: 'Manufacturer name',
                          child: AppTextField(
                            controller: manufacturerController,
                            hintText: 'Select manufacturer name',
                            readOnly: true,
                            onTap: _selectManufacturer,
                            suffixIcon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      Expanded(
                        child: _FieldBlock(
                          label: 'Warranty',
                          child: AppTextField(
                            controller: warrantyController,
                            hintText: 'Enter part warranty',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _FieldBlock(
                          label: 'Stock *',
                          child: _QuantityStepperField(
                            controller: stockController,
                            onDecrease: _decreaseStock,
                            onIncrease: _increaseStock,
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.04),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.05,
              screenHeight * 0.01,
              screenWidth * 0.05,
              screenHeight * 0.03,
            ),
            child: PrimaryActionButton(
              onPressed: _savePart,
              text: AppConstants.saveText.tr,
              backgroundColor: ColorConstants.primaryBtnColor,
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

class _FieldBlock extends StatelessWidget {
  const _FieldBlock({required this.label, required this.child});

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

class _QuantityStepperField extends StatelessWidget {
  const _QuantityStepperField({
    required this.controller,
    required this.onDecrease,
    required this.onIncrease,
  });

  final TextEditingController controller;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      hintText: 'Enter stock quantity',
      keyboardType: TextInputType.number,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ],
      prefixIcon: _StepperIconButton(
        icon: Icons.remove,
        onTap: onDecrease,
      ),
      suffixIcon: _StepperIconButton(
        icon: Icons.add,
        onTap: onIncrease,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.02,
        vertical: screenHeight * 0.018,
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  const _StepperIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      splashRadius: 20,
      icon: Icon(
        icon,
        color: ColorConstants.black,
      ),
    );
  }
}

class _UploadCard extends StatelessWidget {
  const _UploadCard({
    required this.label,
    required this.onTap,
    this.imagePath = '',
    this.imageBytes,
  });

  final String label;
  final String imagePath;
  final Uint8List? imageBytes;
  final VoidCallback onTap;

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
          color: ColorConstants.primaryBtnLightColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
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
                            _UploadPlaceholder(label: label),
                      )
                    else
                      _UploadPlaceholder(label: label),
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
              : _UploadPlaceholder(label: label),
        ),
      ),
    );
  }
}

class _UploadPlaceholder extends StatelessWidget {
  const _UploadPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: screenHeight * 0.04,
          color: ColorConstants.primaryBtnColor,
        ),
        SizedBox(height: screenHeight * 0.008),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: ColorConstants.primaryBtnColor,
            fontFamily: FontConstant.archivoRegular,
          ),
        ),
      ],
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
          color: ColorConstants.primaryBtnLightColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
