import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/outlined_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';

class PurchaseOrderDetailsScreen extends StatelessWidget {
  const PurchaseOrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReceptionistInventoryItem item =
        (Get.arguments as Map?)?['item'] as ReceptionistInventoryItem;

    return Scaffold(
      backgroundColor: ColorConstants.backgroundColor,
      appBar: CommonAppBar(
        title: 'Purchase orders details',
        onBack: Get.back,
        toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
        toolbarContentPadding: EdgeInsets.only(top: screenHeight * 0.012),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          screenWidth * 0.05,
          screenHeight * 0.01,
          screenWidth * 0.05,
          screenHeight * 0.03,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: screenWidth * 0.22,
                child: OutlinedActionButton(
                  onPressed: () => Get.toNamed(
                    RoutesConstants.addPurchaseOrderScreen,
                    arguments: <String, dynamic>{'item': item},
                  ),
                  text: 'Edit',
                  height: screenHeight * 0.045,
                  borderRadius: 24,
                  borderColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.primaryBtnColor,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: ColorConstants.primaryBtnColor,
                  ),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            Container(
              width: screenWidth * 0.17,
              height: screenWidth * 0.17,
              decoration: BoxDecoration(
                color: ColorConstants.primaryBtnLightColor,
                shape: BoxShape.circle,
                border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.person_outline,
                size: screenHeight * 0.04,
                color: ColorConstants.primaryBtnColor,
              ),
            ),
            SizedBox(height: screenHeight * 0.016),
            Text(
              item.title,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
            SizedBox(height: screenHeight * 0.004),
            Text(
              item.headerSubtitle,
              style: TextStyle(
                fontSize: 14,
                color: ColorConstants.greyBB,
                fontFamily: FontConstant.archivoRegular,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            _POStatusBanner(code: item.code, status: item.status),
            SizedBox(height: screenHeight * 0.016),
            _PODetailsCard(details: item.details),
          ],
        ),
      ),
    );
  }
}

class _POStatusBanner extends StatelessWidget {
  const _POStatusBanner({required this.code, required this.status});
  final String code;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.014,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              text: 'Purchase no.  ',
              style: TextStyle(
                color: ColorConstants.grey888,
                fontSize: 14,
                fontFamily: FontConstant.archivoRegular,
              ),
              children: <TextSpan>[
                TextSpan(
                  text: code,
                  style: TextStyle(
                    color: ColorConstants.black,
                    fontWeight: FontWeight.w600,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenHeight * 0.008,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.primaryBtnLightColor,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: ColorConstants.primaryBtnColor,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PODetailsCard extends StatelessWidget {
  const _PODetailsCard({required this.details});
  final Map<String, String> details;

  @override
  Widget build(BuildContext context) {
    return Container(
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
        children: details.entries.map((MapEntry<String, String> entry) {
          final bool isLast = entry.key == details.entries.last.key;
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.011),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 15,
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
                  color: ColorConstants.primaryBtnLightColor,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
