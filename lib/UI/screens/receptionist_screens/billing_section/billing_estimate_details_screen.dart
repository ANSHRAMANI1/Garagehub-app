import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'billing_estimate_details_controller.dart';

class BillingEstimateDetailsScreen
    extends GetView<BillingEstimateDetailsController> {
  const BillingEstimateDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BillingEstimateDetailsController>(
      init: BillingEstimateDetailsController(),
      builder: (BillingEstimateDetailsController controller) {
        final double horizontalPadding = screenWidth * 0.05;
        final double maxContentWidth = 860;
        final MediaQueryData mediaQuery = MediaQuery.of(context);

        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: const TextScaler.linear(1.4)),
          child: Scaffold(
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
                AppConstants.estimateDetailsTitleText.tr,
                style: TextStyle(
                  fontSize: 15,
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
            body: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    screenHeight * 0.02,
                    horizontalPadding,
                    screenHeight * 0.04,
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _PillActionButton(
                              icon: Icons.ios_share_outlined,
                              label: AppConstants.share.tr,
                              onTap: controller.onShareTap,
                            ),
                            SizedBox(width: screenWidth * 0.025),
                            _PillActionButton(
                              icon: Icons.download_outlined,
                              label: AppConstants.downloadInvoiceText.tr,
                              onTap: controller.onDownloadTap,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.014),
                      _EstimateIdRow(controller: controller),
                      SizedBox(height: screenHeight * 0.014),
                      _DualInfoCard(
                        leftTitle: AppConstants.customerInformationText.tr,
                        rightTitle: AppConstants.vehicleInformationText.tr,
                        leftItems: _customerItems(controller),
                        rightItems: _vehicleItems(controller),
                      ),
                      SizedBox(height: screenHeight * 0.018),
                      _DualInfoCard(
                        leftTitle: AppConstants.partsInformationText.tr,
                        rightTitle: AppConstants.estimatedCostText.tr,
                        leftItems: _partsItems(controller),
                        rightItems: _costItems(controller),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<_EstimateInfoItem> _customerItems(
    BillingEstimateDetailsController controller,
  ) {
    return <_EstimateInfoItem>[
      _EstimateInfoItem(
        labelKey: AppConstants.customerNameLabelText,
        valueText: controller.estimate.customerName,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.emailLabelText,
        valueText: controller.estimate.email,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.mobileNumberLabelText,
        valueText: controller.estimate.mobileNumber,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.addressLabelText,
        valueText: controller.estimate.address,
      ),
    ];
  }

  List<_EstimateInfoItem> _vehicleItems(
    BillingEstimateDetailsController controller,
  ) {
    return <_EstimateInfoItem>[
      _EstimateInfoItem(
        labelKey: AppConstants.brandNameLabelText,
        valueText: controller.estimate.brandName,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.vehicleTypeLabelText,
        valueText: controller.estimate.vehicleType,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.vehicleNumberLabelText,
        valueText: controller.estimate.vehicleNumber,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.fuelTypeLabelText,
        valueText: controller.estimate.fuelType,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.vehicleMakeLabelText,
        valueText: controller.estimate.vehicleMake,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.yearOfManufactureLabelText,
        valueText: controller.estimate.yearOfManufacture,
      ),
    ];
  }

  List<_EstimateInfoItem> _partsItems(
    BillingEstimateDetailsController controller,
  ) {
    return <_EstimateInfoItem>[
      _EstimateInfoItem(
        labelKey: AppConstants.partCodeLabelText,
        valueText: controller.estimate.partCode,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.partNameLabelText,
        valueText: controller.estimate.partName,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.quantityRequiredLabelText,
        valueText: controller.estimate.quantityRequired.toString(),
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.priceLabelText,
        valueText: controller.formatCurrency(controller.estimate.partPrice),
      ),
    ];
  }

  List<_EstimateInfoItem> _costItems(
    BillingEstimateDetailsController controller,
  ) {
    return <_EstimateInfoItem>[
      _EstimateInfoItem(
        labelKey: AppConstants.laborCostLabelText,
        valueText: controller.formatCurrency(controller.estimate.laborCost),
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.partsCostLabelText,
        valueText: controller.formatCurrency(controller.estimate.partsCost),
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.gstLabelText,
        valueText: controller.gstLabel,
      ),
      _EstimateInfoItem(
        labelKey: AppConstants.totalLabelText,
        valueText: controller.formatCurrency(controller.estimate.totalAmount),
        isEmphasized: true,
      ),
    ];
  }
}

class _PillActionButton extends StatelessWidget {
  const _PillActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double height = screenHeight * 0.042;
    final double circleSize = height;
    final double overlap = circleSize * 0.35;

    return GestureDetector(
      onTap: onTap,
      child: IntrinsicWidth(
        child: SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                margin: EdgeInsets.only(left: circleSize - overlap),
                height: height,
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: ColorConstants.black,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
                alignment: Alignment.center,
                  child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: ColorConstants.white,
                    fontFamily: FontConstant.archivoMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: ColorConstants.black,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: screenHeight * 0.018,
                  color: ColorConstants.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstimateIdRow extends StatelessWidget {
  const _EstimateIdRow({required this.controller});

  final BillingEstimateDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.014,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.greyE8),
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
              style: TextStyle(
                fontSize: 11,
                color: ColorConstants.grey888,
                fontFamily: FontConstant.archivoRegular,
              ),
              children: [
                TextSpan(text: '${AppConstants.estimateIdLabelText.tr}  '),
                TextSpan(
                  text: controller.estimate.id,
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _StatusChip(label: controller.statusLabel),
        ],
      ),
    );
  }
}

class _DualInfoCard extends StatelessWidget {
  const _DualInfoCard({
    required this.leftTitle,
    required this.rightTitle,
    required this.leftItems,
    required this.rightItems,
  });

  final String leftTitle;
  final String rightTitle;
  final List<_EstimateInfoItem> leftItems;
  final List<_EstimateInfoItem> rightItems;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.02,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.greyE8),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  leftTitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  rightTitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: leftItems
                      .map((_EstimateInfoItem item) => _InfoRow(item: item))
                      .toList(),
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  children: rightItems
                      .map((_EstimateInfoItem item) => _InfoRow(item: item))
                      .toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.item});

  final _EstimateInfoItem item;

  @override
  Widget build(BuildContext context) {
    final String displayValue = item.valueText.trim().isEmpty
        ? AppConstants.noInformationYet.tr
        : item.valueText;
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.01),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              item.labelKey.tr,
              style: TextStyle(
                fontSize: 10.5,
                color: ColorConstants.grey888,
                fontFamily: FontConstant.archivoRegular,
              ),
            ),
          ),
          SizedBox(width: screenWidth * 0.03),
          Expanded(
            child: Text(
              displayValue,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                color: ColorConstants.black,
                fontFamily: item.isEmphasized
                    ? FontConstant.archivoBold
                    : FontConstant.archivoMedium,
                fontWeight: item.isEmphasized
                    ? FontWeight.w700
                    : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.03,
        vertical: screenHeight * 0.006,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.greyF5,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: ColorConstants.grey888,
          fontFamily: FontConstant.archivoMedium,
        ),
      ),
    );
  }
}

class _EstimateInfoItem {
  const _EstimateInfoItem({
    required this.labelKey,
    required this.valueText,
    this.isEmphasized = false,
  });

  final String labelKey;
  final String valueText;
  final bool isEmphasized;
}
