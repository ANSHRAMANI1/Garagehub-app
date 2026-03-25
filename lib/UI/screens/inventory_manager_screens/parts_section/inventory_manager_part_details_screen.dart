import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/UI/common_widgets/common_label_value_row.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'inventory_manager_parts_controller.dart';

class InventoryManagerPartDetailsScreen extends StatelessWidget {
  const InventoryManagerPartDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final InventoryManagerPartsController controller =
        Get.find<InventoryManagerPartsController>();
    final InventoryManagerPartRecord part =
        Get.arguments as InventoryManagerPartRecord? ??
        const InventoryManagerPartRecord(
          partCode: 'PC-001',
          title: 'Engine Oil 5W30',
          units: 25,
          statusLabel: 'Out of stock',
          icon: 'spark',
          date: '05 Feb 2025',
          category: 'Lubricants',
          vendor: 'AutoLube Traders',
          price: '₹450',
          manufacturerName: 'Servo (IOC)',
          warranty: '12 Month',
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
          'Part Details',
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
          screenHeight * 0.02,
          screenWidth * 0.04,
          screenHeight * 0.03,
        ),
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                screenWidth * 0.05,
                screenHeight * 0.02,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 13,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                      children: <InlineSpan>[
                        const TextSpan(text: 'Part Code   '),
                        TextSpan(
                          text: part.partCode,
                          style: TextStyle(
                            fontSize: 15,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoBold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.018),
                  Center(
                    child: part.imageUrl.trim().isNotEmpty
                        ? SizedBox(
                            height: screenHeight * 0.12,
                            child: Image.network(
                              part.imageUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  _buildPartPlaceholder(part.icon),
                            ),
                          )
                        : _buildPartPlaceholder(part.icon),
                  ),
                  SizedBox(height: screenHeight * 0.016),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstants.greyF5,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        part.statusLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: ColorConstants.grey7F,
                          fontFamily: FontConstant.archivoRegular,
                        ),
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
                  CommonLabelValueRow(label: 'Date', value: part.date),
                  CommonLabelValueRow(label: 'Part name', value: part.title),
                  CommonLabelValueRow(label: 'Category', value: part.category),
                  CommonLabelValueRow(label: 'Vendor', value: part.vendor),
                  CommonLabelValueRow(label: 'Stock', value: '${part.units} units'),
                  CommonLabelValueRow(label: 'Price', value: part.price),
                  CommonLabelValueRow(
                    label: 'Manufacturer name',
                    value: part.manufacturerName,
                  ),
                  CommonLabelValueRow(
                    label: 'Warranty',
                    value: part.warranty,
                    bottomSpacing: 0,
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.024),
            PrimaryActionButton(
              onPressed: () => controller.onOpenEditPart(part),
              text: 'Edit part',
              borderRadius: 12,
              backgroundColor: ColorConstants.black,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartPlaceholder(String icon) {
    if (icon == 'spark') {
      return Transform.rotate(
        angle: 0.45,
        child: Icon(
          Icons.bolt_rounded,
          size: screenHeight * 0.09,
          color: ColorConstants.grey9B,
        ),
      );
    }
    return Icon(
      Icons.oil_barrel_outlined,
      size: screenHeight * 0.09,
      color: ColorConstants.grey9B,
    );
  }
}
