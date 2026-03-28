import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';

import 'billing_estimate_details_controller.dart';

class BillingEstimateDetailsScreen
    extends GetView<BillingEstimateDetailsController> {
  const BillingEstimateDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BillingEstimateDetailsController>(
      init: BillingEstimateDetailsController(),
      builder: (BillingEstimateDetailsController controller) {
        final Size viewportSize = MediaQuery.of(context).size;
        final double viewportWidth = viewportSize.width;
        final double viewportHeight = viewportSize.height;
        final double horizontalPadding = viewportWidth * 0.05;
        final double maxContentWidth = 860;
        final bool isCompact = viewportWidth < 700;
        final bool isVeryCompact = viewportWidth < 420;

        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: AppConstants.estimateDetailsTitleText.tr,
            onBack: controller.onBackTap,
            toolbarHeight: kToolbarHeight + (viewportHeight * 0.02),
            toolbarContentPadding: EdgeInsets.only(top: viewportHeight * 0.012),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  viewportHeight * 0.02,
                  horizontalPadding,
                  viewportHeight * 0.04,
                ),
                child: Column(
                  children: [
                    Align(
                      alignment: isCompact
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.end,
                        children: [
                          _PillActionButton(
                            icon: Icons.ios_share_outlined,
                            label: kIsWeb ? 'Share PDF' : AppConstants.share.tr,
                            isEnabled: !controller.isExporting,
                            isFullWidth: isVeryCompact,
                            viewportWidth: viewportWidth,
                            viewportHeight: viewportHeight,
                            onTap: controller.onShareTap,
                          ),
                          _PillActionButton(
                            icon: Icons.download_outlined,
                            label: AppConstants.downloadInvoiceText.tr,
                            isEnabled: !controller.isExporting,
                            isFullWidth: isVeryCompact,
                            viewportWidth: viewportWidth,
                            viewportHeight: viewportHeight,
                            onTap: controller.onDownloadTap,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: viewportHeight * 0.014),
                    _EstimateIdRow(
                      controller: controller,
                      isCompact: isCompact,
                      viewportWidth: viewportWidth,
                      viewportHeight: viewportHeight,
                    ),
                    SizedBox(height: viewportHeight * 0.014),
                    _DualInfoCard(
                      leftTitle: AppConstants.customerInformationText.tr,
                      rightTitle: AppConstants.vehicleInformationText.tr,
                      leftItems: _customerItems(controller),
                      rightItems: _vehicleItems(controller),
                      isCompact: isCompact,
                      viewportWidth: viewportWidth,
                      viewportHeight: viewportHeight,
                    ),
                    SizedBox(height: viewportHeight * 0.018),
                    _DualInfoCard(
                      leftTitle: AppConstants.partsInformationText.tr,
                      rightTitle: AppConstants.estimatedCostText.tr,
                      leftItems: _partsItems(controller),
                      rightItems: _costItems(controller),
                      isCompact: isCompact,
                      viewportWidth: viewportWidth,
                      viewportHeight: viewportHeight,
                    ),
                  ],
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
    required this.viewportWidth,
    required this.viewportHeight,
    this.isEnabled = true,
    this.isFullWidth = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double viewportWidth;
  final double viewportHeight;
  final bool isEnabled;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final double height = viewportHeight * 0.042;
    final double circleSize = height;
    final double overlap = circleSize * 0.35;

    return Opacity(
      opacity: isEnabled ? 1 : 0.6,
      child: IgnorePointer(
        ignoring: !isEnabled,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: isFullWidth ? double.infinity : null,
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
                      padding: EdgeInsets.symmetric(
                        horizontal: viewportWidth * 0.03,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstants.primaryBtnColor,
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
                        color: ColorConstants.primaryBtnColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icon,
                        size: viewportHeight * 0.018,
                        color: ColorConstants.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EstimateIdRow extends StatelessWidget {
  const _EstimateIdRow({
    required this.controller,
    required this.isCompact,
    required this.viewportWidth,
    required this.viewportHeight,
  });

  final BillingEstimateDetailsController controller;
  final bool isCompact;
  final double viewportWidth;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: viewportWidth * 0.04,
        vertical: viewportHeight * 0.014,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.primaryBtnLightColor),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Flex(
        direction: isCompact ? Axis.vertical : Axis.horizontal,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: isCompact
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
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
          if (isCompact) SizedBox(height: viewportHeight * 0.012),
          _StatusChip(
            label: controller.statusLabel,
            viewportWidth: viewportWidth,
            viewportHeight: viewportHeight,
          ),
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
    required this.isCompact,
    required this.viewportWidth,
    required this.viewportHeight,
  });

  final String leftTitle;
  final String rightTitle;
  final List<_EstimateInfoItem> leftItems;
  final List<_EstimateInfoItem> rightItems;
  final bool isCompact;
  final double viewportWidth;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: viewportWidth * 0.04,
        vertical: viewportHeight * 0.02,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.primaryBtnLightColor),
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
          if (isCompact) ...[
            _SectionBlock(
              title: leftTitle,
              items: leftItems,
              viewportHeight: viewportHeight,
              viewportWidth: viewportWidth,
            ),
            SizedBox(height: viewportHeight * 0.014),
            _SectionBlock(
              title: rightTitle,
              items: rightItems,
              viewportHeight: viewportHeight,
              viewportWidth: viewportWidth,
            ),
          ] else ...[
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
            SizedBox(height: viewportHeight * 0.012),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: leftItems
                        .map(
                          (_EstimateInfoItem item) => _InfoRow(
                            item: item,
                            viewportWidth: viewportWidth,
                            viewportHeight: viewportHeight,
                          ),
                        )
                        .toList(),
                  ),
                ),
                SizedBox(width: viewportWidth * 0.04),
                Expanded(
                  child: Column(
                    children: rightItems
                        .map(
                          (_EstimateInfoItem item) => _InfoRow(
                            item: item,
                            viewportWidth: viewportWidth,
                            viewportHeight: viewportHeight,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.title,
    required this.items,
    required this.viewportWidth,
    required this.viewportHeight,
  });

  final String title;
  final List<_EstimateInfoItem> items;
  final double viewportWidth;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12.5,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: viewportHeight * 0.012),
        ...items.map(
          (_EstimateInfoItem item) => _InfoRow(
            item: item,
            viewportWidth: viewportWidth,
            viewportHeight: viewportHeight,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.item,
    required this.viewportWidth,
    required this.viewportHeight,
  });

  final _EstimateInfoItem item;
  final double viewportWidth;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    final String displayValue = item.valueText.trim().isEmpty
        ? AppConstants.noInformationYet.tr
        : item.valueText;
    return Padding(
      padding: EdgeInsets.only(bottom: viewportHeight * 0.01),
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
          SizedBox(width: viewportWidth * 0.03),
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
  const _StatusChip({
    required this.label,
    required this.viewportWidth,
    required this.viewportHeight,
  });

  final String label;
  final double viewportWidth;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: viewportWidth * 0.03,
        vertical: viewportHeight * 0.006,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: ColorConstants.primaryBtnColor,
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
