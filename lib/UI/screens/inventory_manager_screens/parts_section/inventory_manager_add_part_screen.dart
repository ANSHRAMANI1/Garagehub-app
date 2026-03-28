import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/services/dropdown_config_service.dart';
import 'package:image_picker/image_picker.dart';

import 'inventory_manager_parts_controller.dart';

class InventoryManagerAddPartScreen extends StatefulWidget {
  const InventoryManagerAddPartScreen({super.key});

  @override
  State<InventoryManagerAddPartScreen> createState() =>
      _InventoryManagerAddPartScreenState();
}

class _InventoryManagerAddPartScreenState
    extends State<InventoryManagerAddPartScreen> {
  late final InventoryManagerPartsController controller;
  final TextEditingController dateController = TextEditingController();
  final TextEditingController partNameController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController manufacturerController = TextEditingController();
  final TextEditingController warrantyController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();
  InventoryManagerPartRecord? editingPart;
  String existingImageUrl = '';
  XFile? selectedImage;
  Uint8List? selectedImageBytes;
  List<String> get _categoryOptions => DropdownConfigService.to.partCategoryOptions;
  List<String> get _manufacturerOptions =>
      DropdownConfigService.to.manufacturerOptions;

  @override
  void initState() {
    super.initState();
    controller = Get.find<InventoryManagerPartsController>();
    dateController.text = '05 Feb 2025';
    _loadArguments();
  }

  @override
  void dispose() {
    dateController.dispose();
    partNameController.dispose();
    categoryController.dispose();
    vendorController.dispose();
    priceController.dispose();
    stockController.dispose();
    manufacturerController.dispose();
    warrantyController.dispose();
    super.dispose();
  }

  bool get isEditing => editingPart != null;

  void _loadArguments() {
    final dynamic args = Get.arguments;
    if (args is! Map) {
      return;
    }
    final InventoryManagerPartRecord? part =
        args['part'] as InventoryManagerPartRecord?;
    if (part == null) {
      return;
    }
    editingPart = part;
    existingImageUrl = part.imageUrl;
    dateController.text = part.date;
    partNameController.text = part.title;
    categoryController.text = part.category;
    vendorController.text = part.vendor;
    priceController.text = part.price.replaceAll(RegExp(r'[^0-9]'), '');
    stockController.text = part.units.toString();
    manufacturerController.text = part.manufacturerName;
    warrantyController.text = part.warranty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      appBar: CommonAppBar(
        title: isEditing ? 'Edit Part' : 'Add Part',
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
            _buildLabel('Part Image'),
            SizedBox(height: screenHeight * 0.012),
            GestureDetector(
              onTap: _showImageSourceDialog,
              child: Container(
                width: screenWidth * 0.32,
                height: screenWidth * 0.32,
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: selectedImage != null || selectedImageBytes != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            if (selectedImageBytes != null)
                              Image.memory(selectedImageBytes!, fit: BoxFit.cover)
                            else if (!kIsWeb && selectedImage != null)
                              Image.file(
                                File(selectedImage!.path),
                                fit: BoxFit.cover,
                              ),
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
                      : existingImageUrl.trim().isNotEmpty
                          ? Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                Image.network(
                                  existingImageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _buildUploadPlaceholder(),
                                ),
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
            SizedBox(height: screenHeight * 0.02),
            _buildLabel('Date'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: dateController,
              hintText: 'Select',
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Part name'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: partNameController,
              hintText: 'Enter part name',
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Category'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: categoryController,
              hintText: 'Select category',
              readOnly: true,
              onTap: _pickCategory,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Vendor'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: vendorController,
              hintText: 'Select Vendor',
              readOnly: true,
              onTap: _pickVendor,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Price'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: priceController,
              hintText: 'Enter price',
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Stock'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: stockController,
              hintText: 'Enter stock quantity',
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Manufacturer name'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: manufacturerController,
              hintText: 'Select manufacturer name',
              readOnly: true,
              onTap: _pickManufacturer,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Warranty'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: warrantyController,
              hintText: 'Enter part warranty',
            ),
            SizedBox(height: screenHeight * 0.025),
            PrimaryActionButton(
              onPressed: _savePart,
              text: isEditing ? 'Update' : 'Save',
              borderRadius: 12,
              backgroundColor: ColorConstants.primaryBtnColor,
            ),
          ],
        ),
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

  Future<String?> _showSelector(String title, List<String> options) async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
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
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                ...options.map(
                  (String option) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    onTap: () => Navigator.of(context).pop(option),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickVendor() async {
    final List<String> vendors = controller.vendorNames;
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: ColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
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
                  'Select Vendor',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                ...vendors.map(
                  (String vendor) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(vendor),
                    onTap: () => Navigator.of(context).pop(vendor),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selected == null) {
      return;
    }
    vendorController.text = selected;
  }

  Future<void> _pickCategory() async {
    final String? selected = await _showSelector(
      'Select category',
      _categoryOptions,
    );
    if (selected == null) {
      return;
    }
    categoryController.text = selected;
    setState(() {});
  }

  Future<void> _pickManufacturer() async {
    final String? selected = await _showSelector(
      'Select manufacturer',
      _manufacturerOptions,
    );
    if (selected == null) {
      return;
    }
    manufacturerController.text = selected;
    setState(() {});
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
    final String day = picked.day.toString().padLeft(2, '0');
    final List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    dateController.text = '$day ${months[picked.month - 1]} ${picked.year}';
    setState(() {});
  }

  Future<void> _pickImage(ImageSource source) async {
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
        selectedImage = file;
        selectedImageBytes = bytes;
      });
    } catch (_) {
      Get.snackbar(
        'Error',
        'Unable to select part image.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.redAccent,
        colorText: ColorConstants.white,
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

  Future<void> _savePart() async {
    if (partNameController.text.trim().isEmpty ||
        categoryController.text.trim().isEmpty ||
        vendorController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty ||
        manufacturerController.text.trim().isEmpty ||
        warrantyController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all part details.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.redAccent,
        colorText: ColorConstants.white,
      );
      return;
    }
    await controller.savePart(
      documentId: editingPart?.documentId ?? '',
      partCode: editingPart?.partCode ?? '',
      date: dateController.text,
      partName: partNameController.text,
      category: categoryController.text,
      vendorName: vendorController.text,
      price: priceController.text,
      stockQuantity: stockController.text,
      manufacturerName: manufacturerController.text,
      warranty: warrantyController.text,
      existingImageUrl: existingImageUrl,
      imageFile: !kIsWeb && selectedImage != null ? File(selectedImage!.path) : null,
      imageBytes: selectedImageBytes,
      imageFileName: selectedImage?.name,
    );
    if (!mounted) {
      return;
    }
    Get.back();
    Get.snackbar(
      'Success',
      isEditing ? 'Part updated successfully.' : 'Part saved successfully.',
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
