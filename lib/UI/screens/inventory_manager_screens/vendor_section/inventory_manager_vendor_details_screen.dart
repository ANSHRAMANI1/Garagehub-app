import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/common_label_value_row.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'inventory_manager_vendors_controller.dart';

class InventoryManagerVendorDetailsScreen extends StatelessWidget {
  const InventoryManagerVendorDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final InventoryManagerVendorRecord vendor =
        Get.arguments as InventoryManagerVendorRecord? ??
        const InventoryManagerVendorRecord(
          vendorId: 'V001',
          contactPersonName: 'Ramesh Patel',
          vendorName: 'AutoSpare Distributors',
          mobileNumber: '9090909090',
          email: 'ravi.patel@example.com',
          address: 'Katargam, surat',
          categories: <String>['Engine Oil'],
          gender: 'Male',
          logoUrl: '',
          statusLabel: 'Active',
        );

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
          'Vendor Details',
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
          screenWidth * 0.04,
          screenHeight * 0.025,
          screenWidth * 0.04,
          screenHeight * 0.03,
        ),
        child: Column(
          children: <Widget>[
            Container(
              width: screenWidth * 0.16,
              height: screenWidth * 0.16,
              decoration: BoxDecoration(
                color: ColorConstants.white,
                shape: BoxShape.circle,
                border: Border.all(color: ColorConstants.greyE0),
              ),
              alignment: Alignment.center,
              child: vendor.logoUrl.trim().isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        vendor.logoUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.image_outlined,
                          color: ColorConstants.grey9B,
                          size: screenHeight * 0.04,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.image_outlined,
                      color: ColorConstants.grey9B,
                      size: screenHeight * 0.04,
                    ),
            ),
            SizedBox(height: screenHeight * 0.016),
            Text(
              vendor.vendorName,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
            SizedBox(height: screenHeight * 0.004),
            Text(
              vendor.email,
              style: TextStyle(
                fontSize: 14,
                color: ColorConstants.greyBB,
                fontFamily: FontConstant.archivoRegular,
              ),
            ),
            SizedBox(height: screenHeight * 0.025),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.016,
              ),
              decoration: BoxDecoration(
                color: ColorConstants.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ColorConstants.greyE8),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ColorConstants.blackWithAlpha06,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                      children: <InlineSpan>[
                        const TextSpan(text: 'Vendor ID   '),
                        TextSpan(
                          text: vendor.vendorId,
                          style: TextStyle(
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoBold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                      vertical: screenHeight * 0.01,
                    ),
                    decoration: BoxDecoration(
                      color: ColorConstants.greyF5,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      vendor.statusLabel,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ColorConstants.grey7F,
                        fontFamily: FontConstant.archivoMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.018),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                screenWidth * 0.05,
                screenHeight * 0.022,
                screenWidth * 0.05,
                screenHeight * 0.02,
              ),
              decoration: BoxDecoration(
                color: ColorConstants.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ColorConstants.greyE8),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ColorConstants.blackWithAlpha06,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  CommonLabelValueRow(label: 'Contact Person', value: vendor.contactPersonName),
                  CommonLabelValueRow(label: 'Mobile no.', value: vendor.mobileNumber),
                  CommonLabelValueRow(label: 'Vendor name', value: vendor.vendorName),
                  CommonLabelValueRow(label: 'Address', value: vendor.address),
                  CommonLabelValueRow(
                    label: 'Categories Supplied',
                    value: vendor.categories.join(', '),
                  ),
                  CommonLabelValueRow(
                    label: 'Gender',
                    value: vendor.gender,
                    bottomSpacing: 0,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
