import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/screens/edit_profile_section/edit_profile_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';

class EditProfileScreen extends GetView<EditProfileController> {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<EditProfileController>(
      init: EditProfileController(),
      builder: (EditProfileController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 2,
            shadowColor: ColorConstants.blackWithAlpha08,
            scrolledUnderElevation: 2,
            leadingWidth: screenWidth * 0.14,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.04),
              child: CommonBackButton(onTap: Get.back),
            ),
            titleSpacing: 0,
            title: Text(
              controller.screenTitle,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.04,
              screenHeight * 0.02,
              screenWidth * 0.04,
              screenHeight * 0.04,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    GestureDetector(
                      onTap: controller.isSaving
                          ? null
                          : controller.pickProfileImage,
                      child: Container(
                        width: screenWidth * 0.16,
                        height: screenWidth * 0.16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF8F8F8),
                          border: Border.all(color: const Color(0xFFD9D9D9)),
                        ),
                        child: controller.profileImageFile != null
                            ? ClipOval(
                                child: Image.file(
                                  controller.profileImageFile!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : controller.profileImageUrl.isNotEmpty
                            ? ClipOval(
                                child: Image.network(
                                  controller.profileImageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.image_outlined,
                                    color: const Color(0xFFA0A0A0),
                                    size: screenHeight * 0.026,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.image_outlined,
                                color: const Color(0xFFA0A0A0),
                                size: screenHeight * 0.026,
                              ),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: GestureDetector(
                        onTap: controller.isSaving
                            ? null
                            : controller.pickProfileImage,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.028),
                buildLabel('Name'),
                SizedBox(height: screenHeight * 0.01),
                buildInputField(controller.nameController),
                SizedBox(height: screenHeight * 0.022),
                buildLabel('Email'),
                SizedBox(height: screenHeight * 0.01),
                buildInputField(
                  controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: screenHeight * 0.022),
                buildLabel('Mobile no.'),
                SizedBox(height: screenHeight * 0.01),
                buildInputField(
                  controller.mobileController,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: screenHeight * 0.022),
                buildLabel('Address'),
                SizedBox(height: screenHeight * 0.01),
                buildInputField(controller.addressController),
                SizedBox(height: screenHeight * 0.022),
                buildLabel('Date of birth'),
                SizedBox(height: screenHeight * 0.01),
                buildInputField(
                  controller.dateOfBirthController,
                  readOnly: true,
                  onTap: () => controller.pickDate(context),
                  suffixIcon: Icon(
                    Icons.calendar_today_outlined,
                    size: screenHeight * 0.021,
                    color: const Color(0xFF8F8F8F),
                  ),
                ),
                SizedBox(height: screenHeight * 0.022),
                buildLabel('Gender'),
                SizedBox(height: screenHeight * 0.012),
                Row(
                  children: <Widget>[
                    buildGenderOption(
                      title: 'Male',
                      value: 'Male',
                      controller: controller,
                    ),
                    SizedBox(width: screenWidth * 0.06),
                    buildGenderOption(
                      title: 'Female',
                      value: 'Female',
                      controller: controller,
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.022),
                buildLabel('Bio'),
                SizedBox(height: screenHeight * 0.01),
                buildInputField(controller.bioController, maxLines: 2),
                SizedBox(height: screenHeight * 0.03),
                SizedBox(
                  width: double.infinity,
                  height: screenHeight * 0.06,
                  child: PrimaryActionButton(
                    onPressed: controller.saveProfile,
                    height: screenHeight * 0.06,
                    width: double.infinity,
                    borderRadius: 14,
                    isDisabled:
                        controller.isSaving || controller.isUploadingMedia,
                    isLoading:
                        controller.isSaving || controller.isUploadingMedia,
                    loadingWidget: const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    ),
                    text: 'Save',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        fontFamily: FontConstant.archivoMedium,
      ),
    );
  }

  Widget buildInputField(
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      maxLines: maxLines,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black,
        fontFamily: FontConstant.archivoMedium,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: maxLines > 1 ? screenHeight * 0.016 : screenHeight * 0.014,
        ),
        suffixIcon: suffixIcon == null
            ? null
            : Padding(
                padding: EdgeInsets.only(right: screenWidth * 0.04),
                child: suffixIcon,
              ),
        suffixIconConstraints: const BoxConstraints(
          minHeight: 20,
          minWidth: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD3D3D3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD3D3D3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.black, width: 1.1),
        ),
      ),
    );
  }

  Widget buildGenderOption({
    required String title,
    required String value,
    required EditProfileController controller,
  }) {
    final bool isSelected = controller.selectedGender == value;

    return GestureDetector(
      onTap: () => controller.selectGender(value),
      child: Row(
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 1.4),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: screenWidth * 0.018),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF7A7A7A),
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
        ],
      ),
    );
  }
}
