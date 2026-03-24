import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';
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

  ReceptionistInventoryItem? editingItem;
  XFile? selectedImage;
  Uint8List? selectedImageBytes;
  String existingImagePath = '';

  bool get isEditMode => editingItem != null;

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

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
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

  String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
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
      if (result is ReceptionistInventoryItem) {
        setState(() {
          vendorController.text = result.title;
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

  void _savePart() {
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

    final ReceptionistInventoryItem item = homeController.createPartItem(
      existingItem: editingItem,
      date: dateController.text,
      partName: partNameController.text,
      category: categoryController.text,
      vendorName: vendorController.text,
      stock: '${stockController.text.trim()} units',
      price: priceController.text,
      manufacturerName: manufacturerController.text,
      warranty: warrantyController.text,
      imagePath: selectedImage?.path ?? existingImagePath,
    );

    Get.snackbar(
      AppConstants.successText.tr,
      isEditMode ? 'Part updated successfully.' : 'Part created successfully.',
      snackPosition: SnackPosition.BOTTOM,
    );
    Get.back(result: item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.sectionBgGrey,
      appBar: _InventoryAppBar(title: isEditMode ? 'Edit part' : 'Add part'),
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
                        child: _UploadCard(
                          label: 'Part Image',
                          imagePath: selectedImage?.path ?? existingImagePath,
                          imageBytes: selectedImageBytes,
                          onTap: _pickImage,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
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
                      SizedBox(width: screenWidth * 0.02),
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
                      SizedBox(width: screenWidth * 0.02),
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
                            hintText: 'Enter manufacturer name',
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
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
                          child: AppTextField(
                            controller: stockController,
                            hintText: 'Enter stock quantity',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      const Expanded(child: SizedBox.shrink()),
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
              onPressed: _savePart,
              text: AppConstants.saveText.tr,
              backgroundColor: ColorConstants.black,
              textColor: ColorConstants.white,
              height: screenHeight * 0.065,
              borderRadius: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _InventoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _InventoryAppBar({required this.title});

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
        IconButton(
          onPressed: () {},
          icon: Icon(
            Icons.search_outlined,
            color: ColorConstants.black,
            size: screenHeight * 0.026,
          ),
        ),
        IconButton(
          onPressed: () => Get.offAllNamed(RoutesConstants.homeReceptionistScreen),
          icon: Icon(
            Icons.home_outlined,
            color: ColorConstants.black,
            size: screenHeight * 0.026,
          ),
        ),
        SizedBox(width: screenWidth * 0.01),
      ],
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
                    else if (!kIsWeb && imagePath.trim().isNotEmpty)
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
