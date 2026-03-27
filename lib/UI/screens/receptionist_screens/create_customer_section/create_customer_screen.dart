import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_phone_field.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/create_customer_section/create_customer_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CreateCustomerScreen extends GetView<CreateCustomerController> {
  const CreateCustomerScreen({super.key});

  double get _fieldHeight => screenHeight * 0.058;

  EdgeInsetsGeometry get _fieldContentPadding => EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.013,
      );

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CreateCustomerController>(
      init: CreateCustomerController(),
      builder: (CreateCustomerController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: controller.isEditMode
                ? AppConstants.editCustomerTitleText.tr
                : AppConstants.addCustomerTitleText.tr,
            onBack: controller.onBackTap,
            toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
            toolbarContentPadding: EdgeInsets.only(top: screenHeight * 0.012),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildPhotoUploadCard(controller),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: _buildLabeledField(
                              label: '${AppConstants.customerNameLabelText.tr} *',
                              child: AppTextField(
                                controller: controller.nameController,
                                hintText: AppConstants.customerNameHintText.tr,
                                height: _fieldHeight,
                                fontSize: 15,
                                hintFontSize: 14.5,
                                contentPadding: _fieldContentPadding,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.018),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLabeledField(
                              label: AppConstants.emailLabelText.tr,
                              child: AppTextField(
                                controller: controller.emailController,
                                hintText: AppConstants.emailHintText.tr,
                                keyboardType: TextInputType.emailAddress,
                                height: _fieldHeight,
                                fontSize: 15,
                                hintFontSize: 14.5,
                                contentPadding: _fieldContentPadding,
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: _buildLabeledField(
                              label: AppConstants.mobileNumberLabelText.tr,
                              child: CommonPhoneField(
                                controller: controller.mobileNumberController,
                                hintText: AppConstants.mobileNumberHintText.tr,
                                height: _fieldHeight,
                                fontSize: 15,
                                hintFontSize: 14.5,
                                contentPadding: _fieldContentPadding,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.018),
                      Row(
                        children: [
                          Expanded(
                            child: _buildLabeledField(
                              label: AppConstants.alternateMobileNumberLabelText.tr,
                              child: CommonPhoneField(
                                controller: controller.alternateMobileNumberController,
                                hintText: AppConstants.alternateMobileNumberHintText.tr,
                                height: _fieldHeight,
                                fontSize: 15,
                                hintFontSize: 14.5,
                                contentPadding: _fieldContentPadding,
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: _buildLabeledField(
                              label: AppConstants.addressLabelText.tr,
                              child: AppTextField(
                                controller: controller.addressController,
                                hintText: AppConstants.addressHintText.tr,
                                height: _fieldHeight,
                                fontSize: 15,
                                hintFontSize: 14.5,
                                contentPadding: _fieldContentPadding,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.018),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildLabeledField(
                              label: AppConstants.dateOfBirthLabelText.tr,
                              child: AppTextField(
                                controller: controller.dateOfBirthController,
                                hintText: AppConstants.selectDateText.tr,
                                readOnly: true,
                                onTap: () => controller.pickDate(context),
                                height: _fieldHeight,
                                fontSize: 15,
                                hintFontSize: 14.5,
                                contentPadding: _fieldContentPadding,
                                suffixIcon: Icon(
                                  Icons.calendar_today_outlined,
                                  color: ColorConstants.grey888,
                                  size: screenHeight * 0.022,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: _buildLabeledField(
                              label: AppConstants.gender.tr,
                              child: Container(
                                height: _fieldHeight,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.03,
                                ),
                                decoration: BoxDecoration(
                                  color: ColorConstants.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: ColorConstants.primaryBtnBorderColor,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    _buildGenderOption(
                                      controller: controller,
                                      value: AppConstants.maleText.tr,
                                    ),
                                    SizedBox(width: screenWidth * 0.04),
                                    _buildGenderOption(
                                      controller: controller,
                                      value: AppConstants.femaleText.tr,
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
                  onPressed: () => controller.onSaveTap(),
                  text: AppConstants.saveText.tr,
                  isLoading: controller.isSaving,
                  backgroundColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.white,
                  height: screenHeight * 0.065,
                  borderRadius: 12,
                  textSize: 16.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotoUploadCard(CreateCustomerController controller) {
    final bool hasLocalImage = controller.profileImageBytes != null;
    final bool hasRemoteImage = controller.profileImageUrl.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.profilePhotoText.tr,
          style: TextStyle(
            fontSize: 13,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: screenHeight * 0.008),
        GestureDetector(
          onTap: controller.isUploadingPhoto ? null : controller.pickProfileImage,
          child: Container(
            height: _fieldHeight,
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorConstants.greyE0),
            ),
            child: hasLocalImage || hasRemoteImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: _fieldHeight,
                          height: _fieldHeight,
                          child: hasLocalImage
                              ? Image.memory(
                                  controller.profileImageBytes!,
                                  fit: BoxFit.cover,
                                )
                              : CachedNetworkImage(
                                  imageUrl: controller.profileImageUrl,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(
                                    color: ColorConstants.greyF5,
                                  ),
                                ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.03,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.image_outlined,
                                  size: screenHeight * 0.022,
                                  color: ColorConstants.grey888,
                                ),
                                SizedBox(width: screenWidth * 0.015),
                                Expanded(
                                  child: Text(
                                    'Photo selected',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      color: ColorConstants.grey888,
                                      fontFamily: FontConstant.archivoRegular,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.edit_outlined,
                                  color: ColorConstants.grey888,
                                  size: screenHeight * 0.02,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(
                    child: controller.isUploadingPhoto
                        ? CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: ColorConstants.black,
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.file_upload_outlined,
                                size: screenHeight * 0.022,
                                color: ColorConstants.greyBB,
                              ),
                              SizedBox(width: screenWidth * 0.015),
                              Text(
                                AppConstants.uploadText.tr,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ColorConstants.greyBB,
                                  fontFamily: FontConstant.archivoRegular,
                                ),
                              ),
                            ],
                          ),
                  ),
          ),
        ),
      ],
    );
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

  Widget _buildGenderOption({
    required CreateCustomerController controller,
    required String value,
  }) {
    final bool isSelected = controller.selectedGender == value;

    return GestureDetector(
      onTap: () => controller.selectGender(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_off_outlined,
            size: screenHeight * 0.022,
            color: ColorConstants.black,
          ),
          SizedBox(width: screenWidth * 0.01),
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
}
