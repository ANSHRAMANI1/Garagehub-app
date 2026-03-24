import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_back_button.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/customer_home_models.dart';

import 'vehicle_service_history_controller.dart';

class VehicleServiceHistoryScreen
    extends GetView<VehicleServiceHistoryController> {
  const VehicleServiceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VehicleServiceHistoryController>(
      init: VehicleServiceHistoryController(),
      builder: (VehicleServiceHistoryController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            shadowColor: ColorConstants.blackWithAlpha20,
            scrolledUnderElevation: 6,
            leadingWidth: w * 0.12,
            leading: Padding(
              padding: EdgeInsets.only(left: w * 0.035),
              child: CommonBackButton(onTap: Get.back),
            ),
            titleSpacing: 0,
            title: Text(
              AppConstants.vehicleServiceHistoryTitle.tr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoMedium,
              ),
            ),
            centerTitle: false,
          ),
          body: controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.06,
                    vertical: screenWidth * 0.04,
                  ),
                  children: [
                    _buildSectionTitle(AppConstants.myVehicleAtGarage.tr),
                    SizedBox(height: screenHeight * 0.014),
                    if (controller.currentVehicles.isEmpty)
                      _buildEmptyState(AppConstants.noActiveJobs.tr)
                    else
                      ...controller.currentVehicles
                          .map(
                            (CustomerVehicleCard card) => GestureDetector(
                              onTap: () {
                                final jobCard =
                                    controller.buildJobCardFromCurrent(card);
                                Get.toNamed(
                                  RoutesConstants.jobCardDetailsScreen,
                                  arguments: <String, dynamic>{
                                    'jobCard': jobCard,
                                    'isCustomerView': true,
                                  },
                                );
                              },
                              child: _buildCurrentVehicleCard(card),
                            ),
                          ),
                    SizedBox(height: screenHeight * 0.02),
                    _buildSectionTitle(AppConstants.serviceHistoryTitle.tr),
                    SizedBox(height: screenHeight * 0.014),
                    if (controller.serviceHistory.isEmpty)
                      _buildEmptyState(AppConstants.noJobCardsAvailable.tr)
                    else
                      ...controller.serviceHistory
                          .map(
                            (VehicleHistoryEntry entry) => GestureDetector(
                              onTap: () {
                                final jobCard =
                                    controller.buildJobCardFromHistory(entry);
                                Get.toNamed(
                                  RoutesConstants.jobCardDetailsScreen,
                                  arguments: <String, dynamic>{
                                    'jobCard': jobCard,
                                    'isCustomerView': true,
                                  },
                                );
                              },
                              child: _buildHistoryCard(entry),
                            ),
                          ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: ColorConstants.black,
        fontFamily: FontConstant.archivoBold,
      ),
    );
  }

  Widget _buildCurrentVehicleCard(CustomerVehicleCard card) {
    final List<String> stages = <String>[
      'Diagnosis',
      'Approve',
      'Repairing',
      'Testing',
      'Completed',
    ];

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha15,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.jobId,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.008,
                ),
                decoration: BoxDecoration(
                  color: ColorConstants.greyF5,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  card.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.014),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.015,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ColorConstants.greyD5),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: screenWidth * 0.14,
                      height: screenWidth * 0.14,
                      decoration: BoxDecoration(
                        color: ColorConstants.greyF5,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.directions_car_outlined,
                        color: ColorConstants.grey888,
                        size: screenWidth * 0.08,
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.04),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.vehicleNumber,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ColorConstants.black,
                              fontFamily: FontConstant.archivoBold,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.006),
                          Text(
                            '${card.vehicleModel} | ${card.fuelType.toLowerCase()}',
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorConstants.grey888,
                              fontFamily: FontConstant.archivoRegular,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.014),
                Divider(color: ColorConstants.greyE8, height: 1),
                SizedBox(height: screenHeight * 0.012),
                _buildStageTimeline(stages, card.currentStageIndex),
              ],
            ),
          ),
          SizedBox(height: screenHeight * 0.014),
          Row(
            children: [
              Text(
                '•  ',
                style: TextStyle(
                  fontSize: 16,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
              Expanded(
                child: Text(
                  AppConstants.currentlyUnderRepairAtGarage.tr,
                  style: TextStyle(
                    fontSize: 11,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(VehicleHistoryEntry entry) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha15,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                entry.jobId,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.03,
                  vertical: screenHeight * 0.008,
                ),
                decoration: BoxDecoration(
                  color: ColorConstants.greyF5,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  entry.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.014),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.015,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ColorConstants.greyD5),
            ),
            child: Row(
              children: [
                Container(
                  width: screenWidth * 0.14,
                  height: screenWidth * 0.14,
                  decoration: BoxDecoration(
                    color: ColorConstants.greyF5,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.directions_car_outlined,
                    color: ColorConstants.grey888,
                    size: screenWidth * 0.08,
                  ),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.vehicleNumber,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoBold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.006),
                      Text(
                        '${entry.vehicleModel} | ${entry.fuelType.toLowerCase()}',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorConstants.grey888,
                          fontFamily: FontConstant.archivoRegular,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: screenHeight * 0.014),
          Row(
            children: [
              Text(
                '•  ',
                style: TextStyle(
                  fontSize: 16,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
              Expanded(
                child: Text(
                  entry.garageName,
                  style: TextStyle(
                    fontSize: 11,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ),
              Text(
                entry.date,
                style: TextStyle(
                  fontSize: 11,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStageTimeline(List<String> stages, int currentIndex) {
    const double bigDotSize = 12;
    const double smallDotSize = 3;
    const double smallDotSpacing = 4;

    return Column(
      children: [
        SizedBox(
          height: 16,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double segmentWidth = width / stages.length;
              return Stack(
                children: [
                  for (int index = 0; index < stages.length - 1; index++)
                    Positioned(
                      left: (segmentWidth * (index + 0.5)) + (bigDotSize / 2),
                      width: segmentWidth - bigDotSize,
                      top: 0,
                      bottom: 0,
                      child: Transform.translate(
                        offset: const Offset(0, -2),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: smallDotSpacing,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(6, (int dotIndex) {
                              final bool segmentCompleted = index < currentIndex;
                              return SizedBox(
                                width: smallDotSize,
                                height: smallDotSize,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: segmentCompleted
                                        ? ColorConstants.black
                                        : ColorConstants.greyD5,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                  for (int index = 0; index < stages.length; index++)
                    Positioned(
                      left:
                          (segmentWidth * (index + 0.5)) - (bigDotSize / 2),
                      width: bigDotSize,
                      height: bigDotSize,
                      child: Container(
                        width: bigDotSize,
                        height: bigDotSize,
                        decoration: BoxDecoration(
                          color: index <= currentIndex
                              ? ColorConstants.black
                              : ColorConstants.greyD5,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: screenHeight * 0.004),
        Row(
          children: List.generate(stages.length, (int index) {
            final bool isCompleted = index <= currentIndex;
            return Expanded(
              child: Text(
                stages[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.5,
                  color:
                      isCompleted ? ColorConstants.black : ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String title) {
    final double imageSize = screenWidth * 0.26;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.06,
        vertical: screenHeight * 0.03,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha15,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            ImageConstants.notFoundPng,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => SvgPicture.asset(
              ImageConstants.notFoundSvg,
              width: imageSize,
              height: imageSize,
            ),
          ),
          SizedBox(height: screenHeight * 0.014),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ],
      ),
    );
  }
}
