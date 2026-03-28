import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/common_phone_field.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:image_picker/image_picker.dart';

import 'create_job_card_controller.dart';

class CreateJobCardScreen extends GetView<CreateJobCardController> {
  const CreateJobCardScreen({super.key});

  double get _stepTitleSize => 17;
  double get _stepMetaSize => 14;
  double get _nextStepSize => 13.5;
  double get _labelFontSize => 14.5;
  double get _fieldFontSize => 15;
  double get _fieldHintFontSize => 14.5;
  double get _buttonTextSize => 16.5;

  EdgeInsetsGeometry get _fieldContentPadding =>
      EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.013,
      );

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CreateJobCardController>(
      init: CreateJobCardController(),
      builder: (CreateJobCardController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: AppConstants.addJobCardTitleText.tr,
            onBack: controller.onBackTap,
            toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
            toolbarContentPadding: EdgeInsets.only(top: screenHeight * 0.012),
          ),
          body: Column(
            children: [
              _buildStepperCard(controller),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.05,
                    screenHeight * 0.01,
                    screenWidth * 0.05,
                    screenHeight * 0.02,
                  ),
                  child: _buildStepFields(context, controller),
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
                  text: AppConstants.saveAndContinueText.tr,
                  backgroundColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.white,
                  isLoading: controller.isSubmitting,
                  height: screenHeight * 0.065,
                  borderRadius: 22,
                  textSize: _buttonTextSize,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepperCard(CreateJobCardController controller) {
    final String title = controller.currentStepKey.tr;
    final String? nextTitleKey = controller.nextStepKey;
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
          border: Border.all(color: ColorConstants.primaryBtnLightColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: _stepTitleSize,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                Text(
                  '${AppConstants.stepText.tr} ${controller.currentStep + 1} '
                  '${AppConstants.ofText.tr} ${controller.totalSteps}',
                  style: TextStyle(
                    fontSize: _stepMetaSize,
                    fontWeight: FontWeight.w500,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ],
            ),
            if (nextTitleKey != null) ...[
              SizedBox(height: screenHeight * 0.006),
              Text(
                '${AppConstants.nextText.tr} : ${nextTitleKey.tr}',
                style: TextStyle(
                  fontSize: _nextStepSize,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
            ],
            SizedBox(height: screenHeight * 0.014),
            _HorizontalStepper(
              totalSteps: controller.totalSteps,
              currentStep: controller.currentStep,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepFields(
    BuildContext context,
    CreateJobCardController controller,
  ) {
    switch (controller.currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabeledField(
              label: AppConstants.emailLabelText.tr,
              errorText: controller.errorFor('customerEmail'),
              child: _buildCustomerEmailAutocomplete(controller),
            ),
            SizedBox(height: screenHeight * 0.012),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: controller.openCreateCustomer,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Create New Customer'),
                style: TextButton.styleFrom(
                  foregroundColor: ColorConstants.primaryBtnColor,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.mobileNumberLabelText.tr,
              errorText: controller.errorFor('mobileNumber'),
              child: CommonPhoneField(
                controller: controller.mobileNumberController,
                hintText: AppConstants.mobileNumberHintText.tr,
                onChanged: (_) => controller.clearFieldError('mobileNumber'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.customerNameLabelText.tr,
              errorText: controller.errorFor('customerName'),
              child: AppTextField(
                controller: controller.customerNameController,
                hintText: AppConstants.customerNameHintText.tr,
                onChanged: (_) => controller.clearFieldError('customerName'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.addressLabelText.tr,
              errorText: controller.errorFor('address'),
              child: AppTextField(
                controller: controller.addressController,
                hintText: AppConstants.addressHintText.tr,
                textInputAction: TextInputAction.next,
                onChanged: (_) => controller.clearFieldError('address'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.brandNameLabelText.tr,
                    errorText: controller.errorFor('brandName'),
                    child: AppTextField(
                      controller: controller.brandNameController,
                      hintText: AppConstants.brandNameHintText.tr,
                      onChanged: (_) => controller.clearFieldError('brandName'),
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.vehicleTypeLabelText.tr,
                    errorText: controller.errorFor('vehicleType'),
                    child: _buildDropdownField(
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
                  child: _buildLabeledField(
                    label: AppConstants.vehicleNumberLabelText.tr,
                    errorText: controller.errorFor('vehicleNumber'),
                    child: AppTextField(
                      controller: controller.vehicleNumberController,
                      hintText: AppConstants.vehicleNumberHintText.tr,
                      onChanged: (_) => controller.clearFieldError('vehicleNumber'),
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.fuelTypeLabelText.tr,
                    errorText: controller.errorFor('fuelType'),
                    child: _buildDropdownField(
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
                  child: _buildLabeledField(
                    label: AppConstants.vehicleMakeLabelText.tr,
                    errorText: controller.errorFor('vehicleMake'),
                    child: AppTextField(
                      controller: controller.vehicleMakeController,
                      hintText: AppConstants.vehicleMakeHintText.tr,
                      onChanged: (_) => controller.clearFieldError('vehicleMake'),
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.yearOfManufactureLabelText.tr,
                    errorText: controller.errorFor('yearOfManufacture'),
                    child: AppTextField(
                      controller: controller.yearOfManufactureController,
                      hintText: AppConstants.yearOfManufactureHintText.tr,
                      keyboardType: TextInputType.number,
                      onChanged: (_) =>
                          controller.clearFieldError('yearOfManufacture'),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabeledField(
              label: AppConstants.serviceTypeLabelText.tr,
              errorText: controller.errorFor('serviceType'),
              child: _buildDropdownField(
                hintText: AppConstants.selectText.tr,
                items: controller.serviceTypeOptions,
                selectedKey: controller.selectedServiceTypeKey,
                onChanged: controller.onServiceTypeChanged,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.customerComplaintLabelText.tr,
              errorText: controller.errorFor('customerComplaint'),
              child: AppTextField(
                controller: controller.customerComplaintController,
                hintText: AppConstants.customerComplaintHintText.tr,
                onChanged: (_) =>
                    controller.clearFieldError('customerComplaint'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.imageLabelText.tr,
              child: _buildImageUploadField(controller),
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabeledField(
              label: AppConstants.recommendedServiceLabelText.tr,
              errorText: controller.errorFor('recommendedService'),
              child: AppTextField(
                controller: controller.recommendedServiceController,
                hintText: AppConstants.recommendedServiceHintText.tr,
                onChanged: (_) =>
                    controller.clearFieldError('recommendedService'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.recommendationReasonLabelText.tr,
              errorText: controller.errorFor('recommendationReason'),
              child: AppTextField(
                controller: controller.recommendationReasonController,
                hintText: AppConstants.recommendationReasonHintText.tr,
                onChanged: (_) =>
                    controller.clearFieldError('recommendationReason'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabeledField(
              label: AppConstants.laborCostLabelText.tr,
              errorText: controller.errorFor('laborCost'),
              child: AppTextField(
                controller: controller.laborCostController,
                hintText: AppConstants.laborCostHintText.tr,
                keyboardType: TextInputType.number,
                prefixText: '${AppConstants.currencySymbol.tr} ',
                onChanged: (_) => controller.clearFieldError('laborCost'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.partsCostLabelText.tr,
              errorText: controller.errorFor('partsCost'),
              child: AppTextField(
                controller: controller.partsCostController,
                hintText: AppConstants.partsCostHintText.tr,
                keyboardType: TextInputType.number,
                prefixText: '${AppConstants.currencySymbol.tr} ',
                onChanged: (_) => controller.clearFieldError('partsCost'),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
          ],
        );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.employeeIdLabelText.tr,
                    errorText: controller.errorFor('employeeId'),
                    child: _buildMechanicEmailAutocomplete(controller),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.mechanicNameLabelText.tr,
                    errorText: controller.errorFor('mechanicName'),
                    child: AppTextField(
                      controller: controller.mechanicNameController,
                      hintText: AppConstants.mechanicNameHintText.tr,
                      onChanged: (_) => controller.clearFieldError('mechanicName'),
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.012),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: controller.openCreateMechanic,
                icon: const Icon(Icons.build_circle_outlined),
                label: const Text('Create New Mechanic'),
                style: TextButton.styleFrom(
                  foregroundColor: ColorConstants.primaryBtnColor,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.dateTimeLabelText.tr,
              errorText: controller.errorFor('assignedDateTime'),
              child: AppTextField(
                controller: controller.assignedDateTimeController,
                hintText: AppConstants.selectText.tr,
                keyboardType: TextInputType.datetime,
                suffixIcon: Icon(
                  Icons.calendar_today_outlined,
                  color: ColorConstants.grey888,
                ),
                readOnly: true,
                onTap: () => controller.onSelectDate(context),
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
          ],
        );
      case 6:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.partNameLabelText.tr,
                    errorText: controller.errorFor('partName'),
                    child: _buildPartNameAutocomplete(controller),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.partCodeLabelText.tr,
                    errorText: controller.errorFor('partCode'),
                    child: _buildPartCodeAutocomplete(controller),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.012),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: controller.openCreatePart,
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Create New Part'),
                style: TextButton.styleFrom(
                  foregroundColor: ColorConstants.primaryBtnColor,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.quantityRequiredLabelText.tr,
                    errorText: controller.errorFor('quantityRequired'),
                    child: AppTextField(
                      controller: controller.quantityRequiredController,
                      hintText: AppConstants.quantityRequiredHintText.tr,
                      keyboardType: TextInputType.number,
                      onChanged: (_) =>
                          controller.clearFieldError('quantityRequired'),
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.priceLabelText.tr,
                    errorText: controller.errorFor('partPrice'),
                    child: AppTextField(
                      controller: controller.partPriceController,
                      hintText: AppConstants.priceHintText.tr,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => controller.clearFieldError('partPrice'),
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

  Widget _buildLabeledField({
    required String label,
    required Widget child,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: _labelFontSize,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        child,
        if (errorText != null) ...[
          SizedBox(height: screenHeight * 0.006),
          Text(
            errorText,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.red.shade700,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownField({
    required String hintText,
    required List<String> items,
    required String? selectedKey,
    required ValueChanged<String?> onChanged,
  }) {
    final double fieldHeight = screenHeight * 0.062;
    return Container(
      height: fieldHeight,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConstants.primaryBtnLightColor,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(selectedKey) ? selectedKey : null,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: ColorConstants.grey888,
          ),
          hint: Text(
            hintText,
            style: TextStyle(
              fontSize: _fieldHintFontSize,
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
                      fontSize: _fieldFontSize,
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

  Widget _buildImageUploadField(CreateJobCardController controller) {
    final double fieldHeight = screenHeight * 0.14;
    final bool hasImages = controller.workImageFileNames.isNotEmpty;
    return GestureDetector(
      onTap: () => _showImageSourceDialog(controller),
      child: Container(
        height: fieldHeight,
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConstants.primaryBtnLightColor,
          width: 1,
        ),
        ),
        child: Center(
          child: !hasImages
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.upload_outlined,
                      color: ColorConstants.grey888,
                      size: screenHeight * 0.028,
                    ),
                    SizedBox(height: screenHeight * 0.008),
                    Text(
                      AppConstants.uploadText.tr,
                      style: TextStyle(
                        fontSize: _fieldFontSize,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb
                      ? Container(
                          width: double.infinity,
                          height: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.04,
                            vertical: screenHeight * 0.016,
                          ),
                          color: ColorConstants.primaryBtnLightColor,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.collections_outlined,
                                color: ColorConstants.grey888,
                                size: screenHeight * 0.03,
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Text(
                                '${controller.workImageFileNames.length} image${controller.workImageFileNames.length == 1 ? '' : 's'} selected',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: _fieldFontSize,
                                  color: ColorConstants.grey888,
                                  fontFamily: FontConstant.archivoRegular,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              controller.workImageFiles.first,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            if (controller.workImageFileNames.length > 1)
                              Positioned(
                                right: 10,
                                bottom: 10,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.025,
                                    vertical: screenHeight * 0.006,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ColorConstants.blackWithAlpha20,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '+${controller.workImageFileNames.length - 1} more',
                                    style: TextStyle(
                                      color: ColorConstants.white,
                                      fontSize: 11,
                                      fontFamily: FontConstant.archivoMedium,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
        ),
      ),
    );
  }

  Widget _buildCustomerEmailAutocomplete(CreateJobCardController controller) {
    return RawAutocomplete<CustomerSuggestion>(
      textEditingController: controller.emailController,
      focusNode: controller.emailFocusNode,
      optionsBuilder: (TextEditingValue value) {
        return controller.customerEmailOptions(value.text);
      },
      displayStringForOption: (CustomerSuggestion option) => option.email,
      onSelected: controller.onCustomerSelected,
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController textEditingController,
        FocusNode focusNode,
        VoidCallback onFieldSubmitted,
      ) {
        return AppTextField(
          controller: textEditingController,
          hintText: AppConstants.emailHintText.tr,
          keyboardType: TextInputType.emailAddress,
          focusNode: focusNode,
          onChanged: controller.onCustomerEmailChanged,
          fontSize: _fieldFontSize,
          hintFontSize: _fieldHintFontSize,
          contentPadding: _fieldContentPadding,
        );
      },
      optionsViewBuilder: (
        BuildContext context,
        AutocompleteOnSelected<CustomerSuggestion> onSelected,
        Iterable<CustomerSuggestion> options,
      ) {
        return _buildAutocompleteOptions<CustomerSuggestion>(
          options: options,
          onSelected: onSelected,
          itemBuilder: (CustomerSuggestion option) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                option.email,
                style: TextStyle(
                  fontSize: _fieldFontSize,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              if (option.name.isNotEmpty || option.mobileNumber.isNotEmpty)
                Text(
                  [
                    if (option.name.isNotEmpty) option.name,
                    if (option.mobileNumber.isNotEmpty) option.mobileNumber,
                  ].join(' • '),
                  style: TextStyle(
                    fontSize: _fieldHintFontSize,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMechanicEmailAutocomplete(CreateJobCardController controller) {
    return RawAutocomplete<MechanicSuggestion>(
      textEditingController: controller.employeeIdController,
      focusNode: controller.mechanicEmailFocusNode,
      optionsBuilder: (TextEditingValue value) {
        return controller.mechanicEmailOptions(value.text);
      },
      displayStringForOption: (MechanicSuggestion option) => option.primaryValue,
      onSelected: controller.onMechanicSelected,
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController textEditingController,
        FocusNode focusNode,
        VoidCallback onFieldSubmitted,
      ) {
        return AppTextField(
          controller: textEditingController,
          hintText: AppConstants.employeeIdHintText.tr,
          keyboardType: TextInputType.emailAddress,
          focusNode: focusNode,
          onChanged: controller.onMechanicEmailChanged,
          fontSize: _fieldFontSize,
          hintFontSize: _fieldHintFontSize,
          contentPadding: _fieldContentPadding,
        );
      },
      optionsViewBuilder: (
        BuildContext context,
        AutocompleteOnSelected<MechanicSuggestion> onSelected,
        Iterable<MechanicSuggestion> options,
      ) {
        return _buildAutocompleteOptions<MechanicSuggestion>(
          options: options,
          onSelected: onSelected,
          itemBuilder: (MechanicSuggestion option) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                option.primaryValue,
                style: TextStyle(
                  fontSize: _fieldFontSize,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              if (option.name.isNotEmpty || option.employeeId.isNotEmpty)
                Text(
                  [
                    if (option.name.isNotEmpty) option.name,
                    if (option.employeeId.isNotEmpty &&
                        option.employeeId != option.primaryValue)
                      option.employeeId,
                  ].join(' • '),
                  style: TextStyle(
                    fontSize: _fieldHintFontSize,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPartNameAutocomplete(CreateJobCardController controller) {
    return RawAutocomplete<PartSuggestion>(
      textEditingController: controller.partNameController,
      focusNode: controller.partNameFocusNode,
      optionsBuilder: (TextEditingValue value) {
        return controller.partNameOptions(value.text);
      },
      displayStringForOption: (PartSuggestion option) => option.partName,
      onSelected: controller.onPartSelected,
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController textEditingController,
        FocusNode focusNode,
        VoidCallback onFieldSubmitted,
      ) {
        return AppTextField(
          controller: textEditingController,
          hintText: AppConstants.partNameHintText.tr,
          focusNode: focusNode,
          onChanged: controller.onPartNameChanged,
          fontSize: _fieldFontSize,
          hintFontSize: _fieldHintFontSize,
          contentPadding: _fieldContentPadding,
        );
      },
      optionsViewBuilder: (
        BuildContext context,
        AutocompleteOnSelected<PartSuggestion> onSelected,
        Iterable<PartSuggestion> options,
      ) {
        return _buildAutocompleteOptions<PartSuggestion>(
          options: options,
          onSelected: onSelected,
          itemBuilder: (PartSuggestion option) => _buildPartOption(option),
        );
      },
    );
  }

  Widget _buildPartCodeAutocomplete(CreateJobCardController controller) {
    return RawAutocomplete<PartSuggestion>(
      textEditingController: controller.partCodeController,
      focusNode: controller.partCodeFocusNode,
      optionsBuilder: (TextEditingValue value) {
        return controller.partCodeOptions(value.text);
      },
      displayStringForOption: (PartSuggestion option) => option.code,
      onSelected: controller.onPartSelected,
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController textEditingController,
        FocusNode focusNode,
        VoidCallback onFieldSubmitted,
      ) {
        return AppTextField(
          controller: textEditingController,
          hintText: AppConstants.partCodeHintText.tr,
          focusNode: focusNode,
          onChanged: controller.onPartCodeChanged,
          fontSize: _fieldFontSize,
          hintFontSize: _fieldHintFontSize,
          contentPadding: _fieldContentPadding,
        );
      },
      optionsViewBuilder: (
        BuildContext context,
        AutocompleteOnSelected<PartSuggestion> onSelected,
        Iterable<PartSuggestion> options,
      ) {
        return _buildAutocompleteOptions<PartSuggestion>(
          options: options,
          onSelected: onSelected,
          itemBuilder: (PartSuggestion option) => _buildPartOption(option),
        );
      },
    );
  }

  Widget _buildPartOption(PartSuggestion option) {
    final List<String> meta = <String>[
      if (option.code.isNotEmpty) option.code,
      if (option.vendorName.isNotEmpty) option.vendorName,
      if (option.stockQuantity > 0) 'Stock: ${option.stockQuantity}',
      if (option.price > 0)
        '${AppConstants.currencySymbol.tr}${option.price}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          option.partName.isNotEmpty ? option.partName : option.code,
          style: TextStyle(
            fontSize: _fieldFontSize,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoMedium,
          ),
        ),
        if (meta.isNotEmpty)
          Text(
            meta.join(' • '),
            style: TextStyle(
              fontSize: _fieldHintFontSize,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
      ],
    );
  }

  Widget _buildAutocompleteOptions<T extends Object>({
    required Iterable<T> options,
    required AutocompleteOnSelected<T> onSelected,
    required Widget Function(T option) itemBuilder,
  }) {
    final List<T> entries = options.toList();
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: screenWidth * 0.42,
            maxHeight: screenHeight * 0.25,
          ),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) {
              final T option = entries[index];
              return InkWell(
                onTap: () => onSelected(option),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.012,
                  ),
                  child: itemBuilder(option),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showImageSourceDialog(CreateJobCardController controller) {
    Get.dialog<void>(
      _ImageSourceDialog(controller: controller),
      barrierDismissible: true,
      barrierColor: ColorConstants.blackWithAlpha30,
    );
  }
}

class _ImageSourceDialog extends StatelessWidget {
  const _ImageSourceDialog({required this.controller});

  final CreateJobCardController controller;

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
              onTap: () async {
                Get.back<void>();
                await controller.pickWorkImage(ImageSource.gallery);
              },
            ),
          ),
          SizedBox(width: screenWidth * 0.05),
          Expanded(
            child: _ImageSourceOptionCard(
              label: AppConstants.cameraText.tr,
              icon: Icons.photo_camera_outlined,
              onTap: () async {
                Get.back<void>();
                await controller.pickWorkImage(ImageSource.camera);
              },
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalStepper extends StatelessWidget {
  const _HorizontalStepper({
    required this.totalSteps,
    required this.currentStep,
  });

  final int totalSteps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final double dotSize = screenHeight * 0.018;
    return Row(
      children: List<Widget>.generate(totalSteps * 2 - 1, (index) {
        if (index.isOdd) {
          final int lineIndex = (index - 1) ~/ 2;
          final bool isCompleted = lineIndex < currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: isCompleted
                  ? ColorConstants.primaryBtnColor
                  : ColorConstants.primaryBtnMediumLightColor,
            ),
          );
        }

        final int stepIndex = index ~/ 2;
        final bool isCompleted = stepIndex < currentStep;
        final bool isActive = stepIndex == currentStep;
        final Color borderColor = isCompleted || isActive
            ? ColorConstants.primaryBtnColor
            : ColorConstants.primaryBtnMediumLightColor;

        return Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: ColorConstants.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor,
              width: isCompleted || isActive ? 2 : 1.4,
            ),
          ),
          child: isCompleted || isActive
              ? Center(
                  child: Container(
                    width: dotSize * 0.45,
                    height: dotSize * 0.45,
                    decoration: BoxDecoration(
                      color: ColorConstants.primaryBtnColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
              : null,
        );
      }),
    );
  }
}
