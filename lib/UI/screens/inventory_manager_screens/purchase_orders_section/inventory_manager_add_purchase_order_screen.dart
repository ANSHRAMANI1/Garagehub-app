import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';

import 'inventory_manager_purchase_orders_controller.dart';

class InventoryManagerAddPurchaseOrderScreen extends StatefulWidget {
  const InventoryManagerAddPurchaseOrderScreen({super.key});

  @override
  State<InventoryManagerAddPurchaseOrderScreen> createState() =>
      _InventoryManagerAddPurchaseOrderScreenState();
}

class _InventoryManagerAddPurchaseOrderScreenState
    extends State<InventoryManagerAddPurchaseOrderScreen> {
  late final InventoryManagerPurchaseOrdersController controller;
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

  @override
  void initState() {
    super.initState();
    controller = Get.find<InventoryManagerPurchaseOrdersController>();
    purchaseNumberController = TextEditingController(
      text: controller.nextPurchaseOrderCode(),
    );
    purchaseDateController.text = 'Select';
    quantityController.addListener(_updateAmount);
    priceController.addListener(_updateAmount);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: ColorConstants.backgroundColor,
        surfaceTintColor: ColorConstants.transparent,
        elevation: 3,
        shadowColor: ColorConstants.blackWithAlpha08,
        leadingWidth: screenWidth * 0.14,
        leading: Padding(
          padding: EdgeInsets.only(left: screenWidth * 0.04),
          child: CommonBackButton(onTap: () => Get.back()),
        ),
        titleSpacing: 0,
        title: Text(
          'Add Purchase orders',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
          ),
        ),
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
            _buildLabel('Purchase no.'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: purchaseNumberController,
              hintText: '',
              readOnly: true,
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Purchase date'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: purchaseDateController,
              hintText: 'Select',
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Vendor name'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: vendorNameController,
              hintText: 'Select',
              readOnly: true,
              onTap: _selectVendor,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Mobile no.'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: mobileNumberController,
              hintText: 'Enter mobile no.',
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Email'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(controller: emailController, hintText: 'Enter email'),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Address'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(controller: addressController, hintText: 'Enter address'),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Manufacturer name'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: manufacturerNameController,
              hintText: 'Select',
              readOnly: true,
              onTap: _selectPart,
              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Part name'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: partNameController,
              hintText: 'Select',
              readOnly: true,
              onTap: _selectPart,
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
            _buildLabel('Quantity'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: quantityController,
              hintText: 'Enter quantity',
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabel('Amount'),
            SizedBox(height: screenHeight * 0.008),
            AppTextField(
              controller: amountController,
              hintText: 'Enter amount',
              readOnly: true,
            ),
            SizedBox(height: screenHeight * 0.025),
            PrimaryActionButton(
              onPressed: _savePurchaseOrder,
              text: 'Save',
              borderRadius: 12,
              backgroundColor: ColorConstants.black,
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

  void _updateAmount() {
    final int price =
        int.tryParse(priceController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final int quantity =
        int.tryParse(quantityController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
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
    purchaseDateController.text =
        '${picked.day.toString().padLeft(2, '0')} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][picked.month - 1]} ${picked.year}';
    setState(() {});
  }

  Future<void> _selectVendor() async {
    final List<String> vendorOptions = controller.availableVendorNames();
    final String? selected = await _showSelector('Select vendor', vendorOptions);
    if (selected == null) {
      return;
    }
    final VendorRecordModel? vendor = controller.findVendorByName(selected);
    if (vendor == null) {
      return;
    }
    vendorNameController.text = vendor.vendorName;
    mobileNumberController.text = vendor.mobileNumber;
    emailController.text = vendor.email;
    addressController.text = vendor.address;
    setState(() {});
  }

  Future<void> _selectPart() async {
    final List<String> partOptions = controller.availablePartNames();
    final String? selected = await _showSelector('Select part', partOptions);
    if (selected == null) {
      return;
    }
    final PartRecordModel? part = controller.findPartByName(selected);
    if (part == null) {
      return;
    }
    partNameController.text = part.partName;
    manufacturerNameController.text = part.manufacturerName;
    priceController.text = part.price.toString();
    _updateAmount();
  }

  Future<String?> _showSelector(String title, List<String> options) {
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

  Future<void> _savePurchaseOrder() async {
    if (purchaseDateController.text.trim().isEmpty ||
        vendorNameController.text.trim().isEmpty ||
        mobileNumberController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        manufacturerNameController.text.trim().isEmpty ||
        partNameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        quantityController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all purchase order details.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ColorConstants.redAccent,
        colorText: ColorConstants.white,
      );
      return;
    }
    await controller.savePurchaseOrder(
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
    Get.back();
    Get.snackbar(
      'Success',
      'Purchase order saved successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: ColorConstants.green,
      colorText: ColorConstants.white,
    );
  }
}
