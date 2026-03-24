import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/common_dialog.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:image_picker/image_picker.dart';

import 'create_job_card_controller.dart';

class CreateJobCardScreen extends GetView<CreateJobCardController> {
  const CreateJobCardScreen({super.key});

  double get _appBarTitleSize => 18;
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
              AppConstants.addJobCardTitleText.tr,
              style: TextStyle(
                fontSize: _appBarTitleSize,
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
                  backgroundColor: ColorConstants.black,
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
          border: Border.all(color: ColorConstants.greyE8),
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
              label: AppConstants.customerNameLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.emailLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.mobileNumberLabelText.tr,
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
            _buildLabeledField(
              label: AppConstants.addressLabelText.tr,
              child: AppTextField(
                controller: controller.addressController,
                hintText: AppConstants.addressHintText.tr,
                textInputAction: TextInputAction.next,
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
                  child: _buildLabeledField(
                    label: AppConstants.vehicleTypeLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.fuelTypeLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.yearOfManufactureLabelText.tr,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabeledField(
              label: AppConstants.serviceTypeLabelText.tr,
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
              child: AppTextField(
                controller: controller.customerComplaintController,
                hintText: AppConstants.customerComplaintHintText.tr,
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
              child: AppTextField(
                controller: controller.recommendedServiceController,
                hintText: AppConstants.recommendedServiceHintText.tr,
                fontSize: _fieldFontSize,
                hintFontSize: _fieldHintFontSize,
                contentPadding: _fieldContentPadding,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.recommendationReasonLabelText.tr,
              child: AppTextField(
                controller: controller.recommendationReasonController,
                hintText: AppConstants.recommendationReasonHintText.tr,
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
            _buildLabeledField(
              label: AppConstants.partsCostLabelText.tr,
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
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.employeeIdLabelText.tr,
                    child: AppTextField(
                      controller: controller.employeeIdController,
                      hintText: AppConstants.employeeIdHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: _buildLabeledField(
                    label: AppConstants.mechanicNameLabelText.tr,
                    child: AppTextField(
                      controller: controller.mechanicNameController,
                      hintText: AppConstants.mechanicNameHintText.tr,
                      fontSize: _fieldFontSize,
                      hintFontSize: _fieldHintFontSize,
                      contentPadding: _fieldContentPadding,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.016),
            _buildLabeledField(
              label: AppConstants.dateTimeLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.partCodeLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.quantityRequiredLabelText.tr,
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
                  child: _buildLabeledField(
                    label: AppConstants.priceLabelText.tr,
                    child: AppTextField(
                      controller: controller.partPriceController,
                      hintText: AppConstants.priceHintText.tr,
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
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildLabeledField({
    required String label,
    required Widget child,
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
          color: ColorConstants.greyE8,
          width: 1,
        ),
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
    return GestureDetector(
      onTap: () => _showImageSourceDialog(controller),
      child: Container(
        height: fieldHeight,
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ColorConstants.greyE8,
            width: 1,
          ),
        ),
        child: Center(
          child: controller.workImageFile == null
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
                          color: ColorConstants.greyF5,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                color: ColorConstants.grey888,
                                size: screenHeight * 0.03,
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Text(
                                controller.workImageController.text.isEmpty
                                    ? AppConstants.uploadText.tr
                                    : controller.workImageController.text,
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
                      : Image.file(
                          controller.workImageFile!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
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
                  ? ColorConstants.black
                  : ColorConstants.greyD5,
            ),
          );
        }

        final int stepIndex = index ~/ 2;
        final bool isCompleted = stepIndex < currentStep;
        final bool isActive = stepIndex == currentStep;
        final Color borderColor = isCompleted || isActive
            ? ColorConstants.black
            : ColorConstants.greyBB;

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
                      color: ColorConstants.black,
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
