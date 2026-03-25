import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'create_billing_estimate_controller.dart';

class CreateBillingEstimateScreen
    extends GetView<CreateBillingEstimateController> {
  const CreateBillingEstimateScreen({super.key});

  double get _labelFontSize => 14.5;
  double get _fieldFontSize => 15;
  double get _fieldHintFontSize => 14.5;

  EdgeInsetsGeometry get _fieldContentPadding => EdgeInsets.symmetric(
    horizontal: screenWidth * 0.03,
    vertical: screenHeight * 0.013,
  );

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CreateBillingEstimateController>(
      init: CreateBillingEstimateController(),
      builder: (CreateBillingEstimateController controller) {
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
              child: CommonBackButton(onTap: controller.onBackTap),
            ),
            titleSpacing: 0,
            title: Text(
              AppConstants.createEstimateText.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: controller.onSearchTap,
                icon: Icon(
                  Icons.search_outlined,
                  color: ColorConstants.black,
                  size: screenHeight * 0.026,
                ),
              ),
              IconButton(
                onPressed: controller.onHomeTap,
                icon: Icon(
                  Icons.home_outlined,
                  color: ColorConstants.black,
                  size: screenHeight * 0.026,
                ),
              ),
              SizedBox(width: screenWidth * 0.01),
            ],
          ),
          body: Column(
            children: [
              _StepperCard(controller: controller),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.05,
                    screenHeight * 0.01,
                    screenWidth * 0.05,
                    screenHeight * 0.02,
                  ),
                  child: _buildStepFields(controller),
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
                  onPressed: controller.onContinue,
                  text: controller.currentStep == controller.totalSteps - 1
                      ? AppConstants.createEstimateText.tr
                      : AppConstants.saveAndContinueText.tr,
                  backgroundColor: ColorConstants.black,
                  textColor: ColorConstants.white,
                  height: screenHeight * 0.065,
                  borderRadius: 22,
                  textSize: 16.5,
                  isLoading: controller.isSubmitting,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepFields(CreateBillingEstimateController controller) {
    switch (controller.currentStep) {
      case 0:
        return Column(
          children: [
            _LabeledField(
              label: AppConstants.customerNameLabelText.tr,
              fontSize: _labelFontSize,
              child: AppTextField(
                controller: controller.customerNameController,
                hintText: AppConstants.customerNameHintText.tr,
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.emailLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.emailController,
                      hintText: AppConstants.emailHintText.tr,
                      keyboardType: TextInputType.emailAddress,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.mobileNumberLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.mobileNumberController,
                      hintText: AppConstants.mobileNumberHintText.tr,
                      keyboardType: TextInputType.phone,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.016),
            _LabeledField(
              label: AppConstants.addressLabelText.tr,
              fontSize: _labelFontSize,
              child: AppTextField(
                controller: controller.addressController,
                hintText: AppConstants.addressHintText.tr,
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.brandNameLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.brandNameController,
                      hintText: AppConstants.brandNameHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.vehicleTypeLabelText.tr,
                    fontSize: _labelFontSize,
                    child: _DropdownField(
                      hintText: AppConstants.selectText.tr,
                      items: controller.vehicleTypeOptions,
                      selectedKey: controller.selectedVehicleTypeKey,
                      onChanged: controller.onVehicleTypeChanged,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.016),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.vehicleNumberLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.vehicleNumberController,
                      hintText: AppConstants.vehicleNumberHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.fuelTypeLabelText.tr,
                    fontSize: _labelFontSize,
                    child: _DropdownField(
                      hintText: AppConstants.selectText.tr,
                      items: controller.fuelTypeOptions,
                      selectedKey: controller.selectedFuelTypeKey,
                      onChanged: controller.onFuelTypeChanged,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.016),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.vehicleMakeLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.vehicleMakeController,
                      hintText: AppConstants.vehicleMakeHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.yearOfManufactureLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.yearOfManufactureController,
                      hintText: AppConstants.yearOfManufactureHintText.tr,
                      keyboardType: TextInputType.number,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            _LabeledField(
              label: AppConstants.laborCostLabelText.tr,
              fontSize: _labelFontSize,
              child: AppTextField(
                controller: controller.laborCostController,
                hintText: AppConstants.laborCostHintText.tr,
                keyboardType: TextInputType.number,
                prefixText: '${AppConstants.currencySymbol.tr} ',
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _LabeledField(
              label: AppConstants.partsCostLabelText.tr,
              fontSize: _labelFontSize,
              child: AppTextField(
                controller: controller.partsCostController,
                hintText: AppConstants.partsCostHintText.tr,
                keyboardType: TextInputType.number,
                prefixText: '${AppConstants.currencySymbol.tr} ',
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.partNameLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.partNameController,
                      hintText: AppConstants.partNameHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.partCodeLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.partCodeController,
                      hintText: AppConstants.partCodeHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.016),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.quantityRequiredLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.quantityRequiredController,
                      hintText: AppConstants.quantityRequiredHintText.tr,
                      keyboardType: TextInputType.number,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _LabeledField(
                    label: AppConstants.priceLabelText.tr,
                    fontSize: _labelFontSize,
                    child: AppTextField(
                      controller: controller.partPriceController,
                      hintText: AppConstants.priceHintText.tr,
                      keyboardType: TextInputType.number,
                      prefixText: '${AppConstants.currencySymbol.tr} ',
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _StepperCard extends StatelessWidget {
  const _StepperCard({required this.controller});

  final CreateBillingEstimateController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.05,
        screenHeight * 0.02,
        screenWidth * 0.05,
        screenHeight * 0.01,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.02,
        ),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: ColorConstants.blackWithAlpha08,
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: ColorConstants.greyE8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.currentStepKey.tr,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                Text(
                  '${AppConstants.stepText.tr} ${controller.currentStep + 1} '
                  '${AppConstants.ofText.tr} ${controller.totalSteps}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ],
            ),
            if (controller.nextStepKey != null) ...[
              SizedBox(height: screenHeight * 0.006),
              Text(
                '${AppConstants.nextText.tr} : ${controller.nextStepKey!.tr}',
                style: TextStyle(
                  fontSize: 13.5,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
            ],
            SizedBox(height: screenHeight * 0.014),
            Row(
              children: List<Widget>.generate(controller.totalSteps * 2 - 1, (
                int index,
              ) {
                if (index.isOdd) {
                  final bool isPassed = index ~/ 2 < controller.currentStep;
                  return Expanded(
                    child: Container(
                      height: 1.2,
                      color: isPassed
                          ? ColorConstants.black
                          : ColorConstants.greyD2,
                    ),
                  );
                }

                final int stepIndex = index ~/ 2;
                final bool isActive = stepIndex <= controller.currentStep;
                return Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isActive
                          ? ColorConstants.black
                          : ColorConstants.greyD2,
                    ),
                    color: ColorConstants.white,
                  ),
                  child: Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive
                            ? ColorConstants.black
                            : ColorConstants.greyD2,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    required this.fontSize,
  });

  final String label;
  final Widget child;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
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

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.hintText,
    required this.items,
    required this.selectedKey,
    required this.onChanged,
  });

  final String hintText;
  final List<String> items;
  final String? selectedKey;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: screenHeight * 0.062,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstants.greyE8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedKey,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: ColorConstants.grey888,
          ),
          hint: Text(
            hintText,
            style: TextStyle(
              fontSize: 14.5,
              color: ColorConstants.greyBB,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          onChanged: onChanged,
          items: items
              .map(
                (String key) => DropdownMenuItem<String>(
                  value: key,
                  child: Text(
                    key.tr,
                    style: TextStyle(
                      fontSize: 15,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
