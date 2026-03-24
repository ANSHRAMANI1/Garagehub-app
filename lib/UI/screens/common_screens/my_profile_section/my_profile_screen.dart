import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/profile_info_field.dart';

import 'my_profile_controller.dart';

class MyProfileScreen extends GetView<MyProfileController> {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyProfileController>(
      init: MyProfileController(),
      builder: (MyProfileController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 3,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            scrolledUnderElevation: 3,
            leadingWidth: screenWidth * 0.14,
            leading: Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.04),
              child: CommonBackButton(onTap: controller.onBack),
            ),
            titleSpacing: screenWidth * 0.035,
            title: Text(
              controller.screenTitle,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
            actions: <Widget>[
              Padding(
                padding: EdgeInsets.only(right: screenWidth * 0.04),
                child: GestureDetector(
                  onTap: controller.onEdit,
                  child: Container(
                    width: screenWidth * 0.09,
                    height: screenWidth * 0.09,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEDEDED),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: screenHeight * 0.022,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.04,
              screenHeight * 0.02,
              screenWidth * 0.04,
              screenHeight * 0.04,
            ),
            child: Column(
              children: <Widget>[
                _buildHeaderCard(controller),
                SizedBox(height: screenHeight * 0.02),
                _buildGeneralInformationCard(controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(MyProfileController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4E4E4)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: screenWidth * 0.16,
            height: screenWidth * 0.16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF8F8F8),
              border: Border.all(color: const Color(0xFFD9D9D9)),
            ),
            child: controller.profileImagePath != null
                ? ClipOval(
                    child: Image.file(
                      controller.profileImagePath!,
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
          SizedBox(width: screenWidth * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  controller.userName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.005),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.keyboard_return_rounded,
                      size: screenHeight * 0.016,
                      color: const Color(0xFF8B8B8B),
                    ),
                    SizedBox(width: screenWidth * 0.01),
                    Text(
                      controller.roleLabel,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF7D7D7D),
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralInformationCard(MyProfileController controller) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.055,
        screenHeight * 0.022,
        screenWidth * 0.055,
        screenHeight * 0.022,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCDCDC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            controller.sectionTitle,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              fontFamily: FontConstant.archivoBold,
            ),
          ),
          SizedBox(height: screenHeight * 0.018),
          Divider(height: 1, thickness: 1, color: const Color(0xFFE1E1E1)),
          SizedBox(height: screenHeight * 0.022),
          ...controller.primaryFields.map(_buildInfoField),
          SizedBox(height: screenHeight * 0.008),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: controller.secondaryFields
                .asMap()
                .entries
                .map(
                  (MapEntry<int, ProfileInfoField> entry) => Expanded(
                    flex: 1,
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: entry.key == 0 ? screenWidth * 0.06 : 0,
                      ),
                      child: _buildInfoField(entry.value),
                    ),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: screenHeight * 0.012),
          Text(
            controller.bioLabel,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF888888),
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.008),
          Text(
            controller.bio,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              height: 1.55,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(ProfileInfoField field) {
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            field.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF888888),
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.008),
          Text(
            field.value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              height: 1.35,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ],
      ),
    );
  }
}
