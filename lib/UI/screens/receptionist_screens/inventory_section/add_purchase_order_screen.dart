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
import 'package:intl/intl.dart';

class AddPurchaseOrderScreen extends StatefulWidget {
  const AddPurchaseOrderScreen({super.key});

  @override
  State<AddPurchaseOrderScreen> createState() => _AddPurchaseOrderScreenState();
}

class _AddPurchaseOrderScreenState extends State<AddPurchaseOrderScreen> {
  final HomeReceptionistController homeController =
      Get.find<HomeReceptionistController>();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  late final TextEditingController purchaseNumberController;
  final TextEditingController purchaseDateController = TextEditingController();
  final TextEditingController vendorNameController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController manufacturerNameController =
      TextEditingController();
  final TextEditingController partNameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  ReceptionistInventoryItem? editingItem;
  bool isSaving = false;

  bool get isEditMode => editingItem != null;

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
    purchaseNumberController = TextEditingController(
      text: homeController.nextPurchaseOrderCode(),
    );
    quantityController.addListener(_updateAmount);
    priceController.addListener(_updateAmount);
    _loadArguments();
    if (purchaseDateController.text.trim().isEmpty) {
      purchaseDateController.text = _dateFormat.format(DateTime.now());
    }
    _updateAmount();
  }

  @override
  void dispose() {
    purchaseNumberController.dispose();
    purchaseDateController.dispose();
    vendorNameController.dispose();
    mobileNumberController.dispose();
    emailController.dispose();
    addressController.dispose();
    manufacturerNameController.dispose();
    partNameController.dispose();
    priceController.dispose();
    quantityController.dispose();
    amountController.dispose();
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
    purchaseNumberController.text = item.code;
    purchaseDateController.text = item.details['Purchase date'] ?? item.date;
    vendorNameController.text = item.title;
    mobileNumberController.text = item.details['Mobile no.'] ?? '';
    emailController.text = item.primaryMeta;
    addressController.text = item.details['Address'] ?? '';
    manufacturerNameController.text = item.details['Manufacturer name'] ?? '';
    partNameController.text = item.details['Part name'] ?? item.subtitle;
    priceController.text = _digitsOnly(item.details['Price'] ?? '');
    quantityController.text = _digitsOnly(item.details['Quantity'] ?? '');
    amountController.text = _digitsOnly(item.details['Amount'] ?? '');
  }

  String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  void _updateAmount() {
    final int price = int.tryParse(_digitsOnly(priceController.text)) ?? 0;
    final int quantity = int.tryParse(_digitsOnly(quantityController.text)) ?? 0;
    amountController.text = (price * quantity).toString();
    if (mounted) {
      setState(() {});
    }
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
      purchaseDateController.text = _dateFormat.format(picked);
    });
  }

  Future<void> _selectVendor() async {
    final List<String> vendors = homeController.availableVendorNames();
    final String? selected = await _showSelector(
      title: 'Select vendor',
      options: vendors,
      addActionLabel: 'Add new vendor',
      addActionValue: '__add_vendor__',
    );
    if (selected == null) {
      return;
    }
    if (selected == '__add_vendor__') {
      final dynamic result = await Get.toNamed(RoutesConstants.addVendorScreen);
      final ReceptionistInventoryItem? item = _resultItem(result);
      if (item != null) {
        _applyVendor(item);
      }
      return;
    }
    final ReceptionistInventoryItem? vendor = homeController.findVendorByName(
      selected,
    );
    if (vendor != null) {
      _applyVendor(vendor);
    }
  }

  void _applyVendor(ReceptionistInventoryItem vendor) {
    setState(() {
      vendorNameController.text = vendor.title;
      mobileNumberController.text = vendor.details['Mobile no.'] ?? '';
      emailController.text = vendor.primaryMeta;
      addressController.text = vendor.details['Address'] ?? '';
    });
  }

  Future<void> _selectPart() async {
    final List<String> parts = homeController.availablePartNames();
    final String? selected = await _showSelector(
      title: 'Select part',
      options: parts,
      addActionLabel: 'Add new part',
      addActionValue: '__add_part__',
    );
    if (selected == null) {
      return;
    }
    if (selected == '__add_part__') {
      final dynamic result = await Get.toNamed(RoutesConstants.addPartScreen);
      final ReceptionistInventoryItem? item = _resultItem(result);
      if (item != null) {
        _applyPart(item);
      }
      return;
    }
    final ReceptionistInventoryItem? part = homeController.findPartByName(
      selected,
    );
    if (part != null) {
      _applyPart(part);
    }
  }

  void _applyPart(ReceptionistInventoryItem part) {
    setState(() {
      partNameController.text = part.title;
      manufacturerNameController.text =
          part.details['Manufacturer name'] ?? '';
      priceController.text = _digitsOnly(part.details['Price'] ?? '');
      if (vendorNameController.text.trim().isEmpty) {
        vendorNameController.text = part.subtitle;
        final ReceptionistInventoryItem? vendor =
            homeController.findVendorByName(part.subtitle);
        if (vendor != null) {
          mobileNumberController.text = vendor.details['Mobile no.'] ?? '';
          emailController.text = vendor.primaryMeta;
          addressController.text = vendor.details['Address'] ?? '';
        }
      }
      _updateAmount();
    });
  }

  Future<String?> _showSelector({
    required String title,
    required List<String> options,
    String? addActionLabel,
    String? addActionValue,
  }) {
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
              children: [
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
                if (options.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(bottom: screenHeight * 0.012),
                    child: Text(
                      'No records available yet.',
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ),
                ...options.map((String option) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    onTap: () => Navigator.of(context).pop(option),
                  );
                }),
                if (addActionLabel != null && addActionValue != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.add_circle_outline),
                    title: Text(addActionLabel),
                    onTap: () => Navigator.of(context).pop(addActionValue),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _savePurchaseOrder() async {
    if (isSaving) {
      return;
    }
    if (purchaseDateController.text.trim().isEmpty ||
        vendorNameController.text.trim().isEmpty ||
        mobileNumberController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        partNameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty) {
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
      final ReceptionistInventoryItem item =
          await homeController.savePurchaseOrder(
        existingItem: editingItem,
        purchaseDate: purchaseDateController.text,
        vendorName: vendorNameController.text,
        mobileNumber: mobileNumberController.text,
        email: emailController.text,
        address: addressController.text,
        manufacturerName: manufacturerNameController.text,
        partName: partNameController.text,
        price: priceController.text,
        quantity: quantityController.text,
      );

      if (!mounted) {
        return;
      }
      Get.back(
        result: <String, dynamic>{
          'item': item,
          'message': isEditMode
              ? 'Purchase order updated successfully.'
              : 'Purchase order created successfully.',
        },
      );
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        'Unable to save purchase order right now.',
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
      appBar: AppBar(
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
          isEditMode ? 'Edit purchase order' : 'Add purchase order',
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
      ),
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
                  _twoFieldRow(
                    'Purchase no.',
                    'Purchase date *',
                    purchaseNumberController,
                    purchaseDateController,
                    firstReadonly: true,
                    secondReadonly: true,
                    secondSuffix: const Icon(Icons.calendar_today_outlined),
                    secondOnTap: _pickDate,
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _twoFieldRow(
                    'Vendor name *',
                    'Mobile no. *',
                    vendorNameController,
                    mobileNumberController,
                    firstReadonly: true,
                    firstSuffix: const Icon(Icons.keyboard_arrow_down),
                    firstOnTap: _selectVendor,
                    secondKeyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _twoFieldRow(
                    'Email',
                    'Address *',
                    emailController,
                    addressController,
                    firstKeyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _twoFieldRow(
                    'Manufacturer name',
                    'Part name *',
                    manufacturerNameController,
                    partNameController,
                    secondReadonly: true,
                    secondSuffix: const Icon(Icons.keyboard_arrow_down),
                    secondOnTap: _selectPart,
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  _twoFieldRow(
                    'Price *',
                    'Quantity *',
                    priceController,
                    quantityController,
                    firstKeyboardType: TextInputType.number,
                    secondKeyboardType: TextInputType.number,
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Row(
                    children: [
                      Expanded(
                        child: _POField(
                          label: 'Amount',
                          child: AppTextField(
                            controller: amountController,
                            hintText: 'Calculated amount',
                            readOnly: true,
                            prefixText: '${AppConstants.currencySymbol.tr} ',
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
              onPressed: _savePurchaseOrder,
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

  Widget _twoFieldRow(
    String firstLabel,
    String secondLabel,
    TextEditingController firstController,
    TextEditingController secondController, {
    bool firstReadonly = false,
    bool secondReadonly = false,
    Widget? firstSuffix,
    Widget? secondSuffix,
    VoidCallback? firstOnTap,
    VoidCallback? secondOnTap,
    TextInputType firstKeyboardType = TextInputType.text,
    TextInputType secondKeyboardType = TextInputType.text,
  }) {
    return Row(
      children: [
        Expanded(
          child: _POField(
            label: firstLabel,
            child: AppTextField(
              controller: firstController,
              hintText: _hintFor(firstLabel),
              readOnly: firstReadonly,
              onTap: firstOnTap,
              keyboardType: firstKeyboardType,
              suffixIcon: firstSuffix,
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.02),
        Expanded(
          child: _POField(
            label: secondLabel,
            child: AppTextField(
              controller: secondController,
              hintText: _hintFor(secondLabel),
              readOnly: secondReadonly,
              onTap: secondOnTap,
              keyboardType: secondKeyboardType,
              suffixIcon: secondSuffix,
            ),
          ),
        ),
      ],
    );
  }

  String _hintFor(String label) {
    switch (label) {
      case 'Purchase no.':
        return 'Auto generated';
      case 'Purchase date *':
        return 'Select';
      case 'Vendor name *':
      case 'Part name *':
        return 'Select';
      case 'Mobile no. *':
        return 'Enter mobile no.';
      case 'Email':
        return 'Enter email';
      case 'Address *':
        return 'Enter address';
      case 'Manufacturer name':
        return 'Enter manufacturer name';
      case 'Price *':
        return 'Enter price';
      default:
        return 'Enter quantity';
    }
  }
}

class _POField extends StatelessWidget {
  const _POField({required this.label, required this.child});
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
