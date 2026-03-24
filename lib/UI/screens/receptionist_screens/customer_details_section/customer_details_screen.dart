import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/customer_details_section/customer_details_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class CustomerDetailsScreen extends GetView<CustomerDetailsController> {
  const CustomerDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CustomerDetailsController>(
      init: CustomerDetailsController(),
      builder: (CustomerDetailsController controller) {
        final customer = controller.customer;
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
              AppConstants.customerDetailsTitleText.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: controller.onEditTap,
                icon: Icon(
                  Icons.edit_outlined,
                  color: ColorConstants.black,
                  size: screenHeight * 0.026,
                ),
              ),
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
          body: controller.isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: ColorConstants.black,
                  ),
                )
              : customer == null
                  ? Center(
                      child: Text(
                        AppConstants.noCustomersAvailableText.tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoMedium,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        screenWidth * 0.03,
                        screenHeight * 0.02,
                        screenWidth * 0.03,
                        screenHeight * 0.03,
                      ),
                      child: Column(
                        children: [
                Container(
                  width: screenWidth * 0.17,
                  height: screenWidth * 0.17,
                  decoration: BoxDecoration(
                    color: ColorConstants.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: ColorConstants.greyE0),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.person_outline,
                    size: screenHeight * 0.04,
                    color: ColorConstants.grey888,
                  ),
                ),
                SizedBox(height: screenHeight * 0.016),
                Text(
                  controller.homeController.customerDisplayName(customer),
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
                SizedBox(height: screenHeight * 0.004),
                Text(
                  controller.homeController.customerDisplayValue(customer.email),
                  style: TextStyle(
                    fontSize: 14,
                    color: ColorConstants.greyBB,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
                SizedBox(height: screenHeight * 0.016),
                SizedBox(
                  width: screenWidth * 0.34,
                  child: OutlinedActionButton(
                    onPressed: controller.onEditTap,
                    text: AppConstants.edit.tr,
                    height: screenHeight * 0.05,
                    borderRadius: 24,
                    borderColor: ColorConstants.black,
                    textColor: ColorConstants.black,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: ColorConstants.black,
                      size: screenHeight * 0.02,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.03,
                    vertical: screenHeight * 0.014,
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
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        AppConstants.customerIdLabelText.tr,
                        controller.homeController.customerLabel(customer),
                      ),
                      _buildDetailRow(
                        AppConstants.mobileNumberLabelText.tr,
                        controller.homeController
                            .customerDisplayValue(customer.mobileNumber),
                      ),
                      _buildDetailRow(
                        AppConstants.alternateMobileNumberLabelText.tr,
                        controller.homeController.customerDisplayValue(
                          customer.alternateMobileNumber,
                        ),
                      ),
                      _buildDetailRow(
                        AppConstants.addressLabelText.tr,
                        controller.homeController
                            .customerDisplayValue(customer.address),
                      ),
                      _buildDetailRow(
                        AppConstants.dateOfBirthLabelText.tr,
                        controller.formattedDateOfBirth,
                      ),
                      _buildDetailRow(
                        AppConstants.gender.tr,
                        controller.homeController
                            .customerDisplayValue(customer.gender),
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                        ],
                      ),
                    ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: screenHeight * 0.011),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 16,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: ColorConstants.greyF5,
          ),
      ],
    );
  }
}
