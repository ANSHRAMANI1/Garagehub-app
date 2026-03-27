import 'package:flutter/material.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/job_card_details_receptionist_section/receptionist_job_card_details_controller.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class ReceptionistJobCardDetailsScreen
    extends GetView<ReceptionistJobCardDetailsController> {
  const ReceptionistJobCardDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ReceptionistJobCardDetailsController>(
      init: ReceptionistJobCardDetailsController(),
      builder: (ReceptionistJobCardDetailsController controller) {
        final double horizontalPadding = screenWidth * 0.05;
        final double maxContentWidth = 860;
        final MediaQueryData mediaQuery = MediaQuery.of(context);

        return MediaQuery(
          data: mediaQuery.copyWith(textScaleFactor: 1.4),
          child: Scaffold(
            backgroundColor: ColorConstants.backgroundColor,
            appBar: CommonAppBar(
              title: AppConstants.jobCardDetailsTitleText.tr,
              onBack: controller.onBackTap,
              backgroundColor: ColorConstants.backgroundColor,
              toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
              toolbarContentPadding: EdgeInsets.only(top: screenHeight * 0.01),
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
                        child: _StatusTimelineButton(
                          onTap: controller.onStatusTimelineTap,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.012),
                      _JobCardIdRow(controller: controller),
                      SizedBox(height: screenHeight * 0.012),
                      _EmployeeSummaryRow(controller: controller),
                      SizedBox(height: screenHeight * 0.02),
                      _CustomerVehicleInfoCard(
                        customerItems: _customerInfo(controller),
                        vehicleItems: _vehicleInfo(controller),
                      ),
                      SizedBox(height: screenHeight * 0.018),
                    _WorkRequestedCard(controller: controller),
                      SizedBox(height: screenHeight * 0.018),
                    _InfoCard(
                      titleKey: AppConstants.recommendedServicesText,
                      items: _recommendedServiceInfo(controller),
                    ),
                    SizedBox(height: screenHeight * 0.018),
                    _PartsCostInfoCard(
                      partsItems: _partsInfo(controller),
                      costItems: _estimatedCostInfo(controller),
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

  List<_InfoItem> _customerInfo(
    ReceptionistJobCardDetailsController controller,
  ) {
    return [
      _InfoItem(
        labelKey: AppConstants.customerNameLabelText,
        valueText: controller.customerName,
      ),
      _InfoItem(
        labelKey: AppConstants.emailLabelText,
        valueText: controller.jobCard.email,
      ),
      _InfoItem(
        labelKey: AppConstants.mobileNumberLabelText,
        valueText: controller.jobCard.mobileNumber,
      ),
      _InfoItem(
        labelKey: AppConstants.addressLabelText,
        valueText: controller.jobCard.address,
      ),
    ];
  }

  List<_InfoItem> _vehicleInfo(
    ReceptionistJobCardDetailsController controller,
  ) {
    return [
      _InfoItem(
        labelKey: AppConstants.brandNameLabelText,
        valueText: controller.jobCard.brandName,
      ),
      _InfoItem(
        labelKey: AppConstants.vehicleTypeLabelText,
        valueText: controller.jobCard.vehicleType,
      ),
      _InfoItem(
        labelKey: AppConstants.vehicleNumberLabelText,
        valueText: controller.vehicleNumber,
      ),
      _InfoItem(
        labelKey: AppConstants.fuelTypeLabelText,
        valueText: controller.jobCard.fuelType,
      ),
      _InfoItem(
        labelKey: AppConstants.vehicleMakeLabelText,
        valueText: controller.jobCard.vehicleMake,
      ),
      _InfoItem(
        labelKey: AppConstants.yearOfManufactureLabelText,
        valueText: controller.jobCard.yearOfManufacture,
      ),
    ];
  }

  List<_InfoItem> _recommendedServiceInfo(
    ReceptionistJobCardDetailsController controller,
  ) {
    return [
      _InfoItem(
        labelKey: AppConstants.recommendedServiceLabelText,
        valueText: controller.jobCard.recommendedService,
      ),
      _InfoItem(
        labelKey: AppConstants.recommendationReasonLabelText,
        valueText: controller.jobCard.recommendationReason,
      ),
    ];
  }

  List<_InfoItem> _partsInfo(
    ReceptionistJobCardDetailsController controller,
  ) {
    return [
      _InfoItem(
        labelKey: AppConstants.partCodeLabelText,
        valueText: controller.jobCard.partCode,
      ),
      _InfoItem(
        labelKey: AppConstants.partNameLabelText,
        valueText: controller.jobCard.partName,
      ),
      _InfoItem(
        labelKey: AppConstants.quantityRequiredLabelText,
        valueText: controller.jobCard.quantityRequired,
      ),
      _InfoItem(
        labelKey: AppConstants.priceLabelText,
        valueText: controller.jobCard.partPrice,
      ),
    ];
  }

  List<_InfoItem> _estimatedCostInfo(
    ReceptionistJobCardDetailsController controller,
  ) {
    return [
      _InfoItem(
        labelKey: AppConstants.laborCostLabelText,
        valueText: controller.formattedLaborCost,
      ),
      _InfoItem(
        labelKey: AppConstants.partsCostLabelText,
        valueText: controller.formattedPartsCost,
      ),
      _InfoItem(
        labelKey: AppConstants.gstLabelText,
        valueText: AppConstants.noInformationYet.tr,
      ),
      _InfoItem(
        labelKey: AppConstants.totalLabelText,
        valueText: controller.formattedTotalCost,
        isEmphasized: true,
      ),
    ];
  }
}

class _JobCardIdRow extends StatelessWidget {
  const _JobCardIdRow({required this.controller});

  final ReceptionistJobCardDetailsController controller;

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
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RichText(
            text: TextSpan(
              text: '${AppConstants.jobCardIdLabelText.tr}: ',
              style: TextStyle(
                fontSize: 12.5,
                color: ColorConstants.grey888,
                fontFamily: FontConstant.archivoRegular,
              ),
              children: [
                TextSpan(
                  text: controller.jobCardId,
                  style: TextStyle(
                    fontSize: 13.5,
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

class _EmployeeSummaryRow extends StatelessWidget {
  const _EmployeeSummaryRow({required this.controller});

  final ReceptionistJobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.012,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.greyE8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: '${AppConstants.employeeIdLabelText.tr}: ',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: ColorConstants.grey888,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                    children: [
                      TextSpan(
                        text: controller.jobCard.employeeId.isNotEmpty
                            ? controller.jobCard.employeeId
                            : AppConstants.noInformationYet.tr,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoMedium,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _StatusChip(label: AppConstants.activeText.tr),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Row(
            children: [
              Container(
                width: screenHeight * 0.052,
                height: screenHeight * 0.052,
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: ColorConstants.greyE8),
                ),
                child: Icon(
                  Icons.person_outline,
                  color: ColorConstants.grey888,
                  size: screenHeight * 0.026,
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.jobCard.mechanicName.isNotEmpty
                          ? controller.jobCard.mechanicName
                          : controller.customerName,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoMedium,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.003),
                    Text(
                      AppConstants.inventoryManagerText.tr,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppConstants.assignedDateLabelText.tr,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: ColorConstants.grey888,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.004),
                  Text(
                    controller.formattedAssignedDate,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoMedium,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Container(
            width: double.infinity,
            height: 1,
            color: ColorConstants.greyE8,
          ),
          SizedBox(height: screenHeight * 0.012),
          _EmployeeStatsRow(),
        ],
      ),
    );
  }
}

class _EmployeeStatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InlineStatItem(
            icon: Icons.calendar_today_outlined,
            labelKey: AppConstants.joiningDateLabelText,
            valueKey: AppConstants.noInformationYet,
          ),
        ),
        _VerticalDivider(),
        Expanded(
          child: _InlineStatItem(
            icon: Icons.badge_outlined,
            labelKey: AppConstants.employeeStatusLabelText,
            valueKey: AppConstants.noInformationYet,
          ),
        ),
        _VerticalDivider(),
        Expanded(
          child: _InlineStatItem(
            icon: Icons.schedule_outlined,
            labelKey: AppConstants.workShiftLabelText,
            valueKey: AppConstants.noInformationYet,
          ),
        ),
        _VerticalDivider(),
        Expanded(
          child: _InlineStatItem(
            icon: Icons.work_outline_rounded,
            labelKey: AppConstants.workExperienceLabelText,
            valueKey: AppConstants.noInformationYet,
          ),
        ),
      ],
    );
  }
}

class _InlineStatItem extends StatelessWidget {
  const _InlineStatItem({
    required this.icon,
    required this.labelKey,
    required this.valueKey,
  });

  final IconData icon;
  final String labelKey;
  final String valueKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: screenHeight * 0.038,
          height: screenHeight * 0.038,
          decoration: BoxDecoration(
            color: ColorConstants.primaryBtnLightColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ColorConstants.greyE8),
          ),
          child: Icon(
            icon,
            color: ColorConstants.grey888,
            size: screenHeight * 0.02,
          ),
        ),
        SizedBox(width: screenWidth * 0.015),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                labelKey.tr,
                style: TextStyle(
                  fontSize: 10.5,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
              SizedBox(height: screenHeight * 0.003),
              Text(
                valueKey.tr,
                style: TextStyle(
                  fontSize: 11.5,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: screenHeight * 0.045,
      color: ColorConstants.greyE8,
    );
  }
}

class _StatusTimelineButton extends StatelessWidget {
  const _StatusTimelineButton({required this.onTap});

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
                  color: ColorConstants.primaryBtnColor,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  AppConstants.statusTimelineText.tr,
                  style: TextStyle(
                    fontSize: 13.5,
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
                  Icons.history_toggle_off_outlined,
                  size: screenHeight * 0.02,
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

class _WorkRequestedCard extends StatelessWidget {
  const _WorkRequestedCard({required this.controller});

  final ReceptionistJobCardDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final List<String> imageUrls = controller.jobCard.resolvedWorkRequestedImageUrls;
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
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppConstants.workRequestedDetailsText.tr,
            style: TextStyle(
              fontSize: 15,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoBold,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: screenHeight * 0.012),
          _InfoRow(
            labelKey: AppConstants.serviceTypeLabelText,
            valueText: controller.jobCard.serviceType,
          ),
          _InfoRow(
            labelKey: AppConstants.customerComplaintLabelText,
            valueText: controller.jobCard.customerComplaint,
          ),
          _InfoRow(
            labelKey: 'Diagnosis time',
            valueText: controller.diagnosisTimeLabel,
          ),
          _InfoRow(
            labelKey: 'Repair time',
            valueText: controller.repairTimeLabel,
          ),
          SizedBox(height: screenHeight * 0.012),
          Wrap(
            spacing: screenWidth * 0.02,
            runSpacing: screenHeight * 0.012,
            children: imageUrls.isEmpty
                ? <Widget>[
                    SizedBox(
                      width: (screenWidth - (screenWidth * 0.14)) / 2,
                      child: _ImagePlaceholder(),
                    ),
                  ]
                : imageUrls
                    .map(
                      (String imageUrl) => SizedBox(
                        width: (screenWidth - (screenWidth * 0.14)) / 2,
                        child: _NetworkImagePlaceholder(imageUrl: imageUrl),
                      ),
                    )
                    .toList(),
          ),
        ],
      ),
    );
  }
}

class _NetworkImagePlaceholder extends StatelessWidget {
  const _NetworkImagePlaceholder({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: screenHeight * 0.11,
      decoration: BoxDecoration(
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstants.greyE8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _ImagePlaceholder(),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: screenHeight * 0.11,
      decoration: BoxDecoration(
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstants.greyE8),
      ),
      child: Icon(
        Icons.image_outlined,
        color: ColorConstants.grey888,
        size: screenHeight * 0.028,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.titleKey, required this.items});

  final String titleKey;
  final List<_InfoItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenHeight * 0.018,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorConstants.greyE8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titleKey.tr,
            style: TextStyle(
              fontSize: 15,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoBold,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: screenHeight * 0.012),
          Column(
            children: items
                .map(
                  (item) => _InfoRow(
                    labelKey: item.labelKey,
                    valueText: item.valueText,
                    isEmphasized: item.isEmphasized,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _CustomerVehicleInfoCard extends StatelessWidget {
  const _CustomerVehicleInfoCard({
    required this.customerItems,
    required this.vehicleItems,
  });

  final List<_InfoItem> customerItems;
  final List<_InfoItem> vehicleItems;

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
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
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
                  AppConstants.customerInformationText.tr,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  AppConstants.vehicleInformationText.tr,
                  style: TextStyle(
                    fontSize: 14.5,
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
                  children: customerItems
                      .map(
                        (item) => _InfoRow(
                          labelKey: item.labelKey,
                          valueText: item.valueText,
                          isEmphasized: item.isEmphasized,
                        ),
                      )
                      .toList(),
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  children: vehicleItems
                      .map(
                        (item) => _InfoRow(
                          labelKey: item.labelKey,
                          valueText: item.valueText,
                          isEmphasized: item.isEmphasized,
                        ),
                      )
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

class _PartsCostInfoCard extends StatelessWidget {
  const _PartsCostInfoCard({
    required this.partsItems,
    required this.costItems,
  });

  final List<_InfoItem> partsItems;
  final List<_InfoItem> costItems;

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
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 16,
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
                  AppConstants.partsInformationText.tr,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  AppConstants.estimatedCostText.tr,
                  style: TextStyle(
                    fontSize: 14.5,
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
                  children: partsItems
                      .map(
                        (item) => _InfoRow(
                          labelKey: item.labelKey,
                          valueText: item.valueText,
                          isEmphasized: item.isEmphasized,
                        ),
                      )
                      .toList(),
                ),
              ),
              SizedBox(width: screenWidth * 0.04),
              Expanded(
                child: Column(
                  children: costItems
                      .map(
                        (item) => _InfoRow(
                          labelKey: item.labelKey,
                          valueText: item.valueText,
                          isEmphasized: item.isEmphasized,
                        ),
                      )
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
  const _InfoRow({
    required this.labelKey,
    this.valueText,
    this.isEmphasized = false,
  });

  final String labelKey;
  final String? valueText;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final String resolvedValue = valueText ?? '';
    final String displayValue =
        resolvedValue.trim().isEmpty ? AppConstants.noInformationYet.tr : resolvedValue;
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.01),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              labelKey.tr,
              style: TextStyle(
                fontSize: 12,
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
                fontSize: 12.5,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoMedium,
                fontWeight: isEmphasized ? FontWeight.w700 : FontWeight.w600,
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
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          color: ColorConstants.grey888,
          fontFamily: FontConstant.archivoMedium,
        ),
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem({
    required this.labelKey,
    this.valueText,
    this.isEmphasized = false,
  });

  final String labelKey;
  final String? valueText;
  final bool isEmphasized;
}
