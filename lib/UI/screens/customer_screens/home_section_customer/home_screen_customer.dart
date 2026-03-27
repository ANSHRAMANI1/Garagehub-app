import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/screens/customer_screens/home_section_customer/widgets/suggested_repair_card.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/customer_home_models.dart';

import 'home_controller_customer.dart';

class HomeCustomerScreen extends GetView<HomeCustomerController> {
  const HomeCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeCustomerController>(
      init: HomeCustomerController(),
      builder: (HomeCustomerController controller) {
        final Widget content = controller.hasNoData
            ? buildEmptyState()
            : buildContent(controller);

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: <Color>[
                Color(0xFFE8F3FD),
                Color(0xFFFAF6ED),
              ],
              transform: GradientRotation(46.452 * math.pi / 180),
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: false,
            appBar: CommonAppBar(
              title: '',
              backgroundColor: Colors.transparent,
              showBackButton: false,
              titleChild: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.toNamed(RoutesConstants.profileScreen),
                    child: Container(
                      width: screenWidth * 0.10,
                      height: screenWidth * 0.10,
                      decoration: BoxDecoration(
                        color: ColorConstants.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_outline,
                        color: ColorConstants.grey888,
                        size: screenWidth * 0.05,
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Text(
                      '${AppConstants.heyGreeting.tr} ${controller.userName} 👋',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoBold,
                      ),
                    ),
                  ),
                ],
              ),
              bottomHeight: screenHeight * 0.09,
              bottomChild: AppTextField(
                controller: controller.searchController,
                hintText: AppConstants.searchHintText.tr,
                onChanged: controller.onSearchChanged,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.search,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: ColorConstants.greyBB,
                  size: screenHeight * 0.024,
                ),
                suffixIcon: controller.searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          controller.searchController.clear();
                          controller.onSearchChanged('');
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          color: ColorConstants.greyBB,
                          size: screenHeight * 0.022,
                        ),
                      ),
                height: screenHeight * 0.06,
              ),
              actionItems: <CommonAppBarAction>[
                CommonAppBarAction(
                  icon: Icons.notifications_outlined,
                  onTap: () => Get.toNamed(RoutesConstants.notificationsScreen),
                ),
              ],
            ),
            body: controller.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: controller.refreshData,
                    child: content,
                  ),
          ),
        );
      },
    );
  }

  Widget buildContent(HomeCustomerController controller) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.06,
        vertical: screenWidth * 0.04,
      ),
      children: [
        buildSectionHeader(
          title: AppConstants.myVehicleAtGarage.tr,
          onSeeAll: controller.onSeeAllVehicles,
        ),
        SizedBox(height: screenHeight * 0.015),
        if (controller.filteredVehicles.isEmpty)
          _buildInlineEmptyState(AppConstants.noActiveJobs.tr)
        else
          ...controller.filteredVehicles.take(1).map(
            (CustomerVehicleCard card) => GestureDetector(
              onTap: () {
                final jobCard = controller.buildJobCardFromVehicle(card);
                Get.toNamed(
                  RoutesConstants.jobCardDetailsScreen,
                  arguments: <String, dynamic>{
                    'jobCard': jobCard,
                    'isCustomerView': true,
                  },
                );
              },
              child: buildVehicleCard(card),
            ),
          ),
        SizedBox(height: screenHeight * 0.02),
        buildSectionHeader(
          title: AppConstants.suggestedRepairs.tr,
          onSeeAll: controller.onSeeAllRepairs,
        ),
        SizedBox(height: screenHeight * 0.015),
        ...controller.filteredRepairs.map(
          (SuggestedRepairCard card) => GestureDetector(
            onTap: () => controller.openSuggestedRepair(card),
            child: SuggestedRepairCardWidget(
              jobId: card.jobId,
              status: card.status,
              title: card.title,
              description: card.description,
              showApproveAction: card.isApprovalRequired,
              onApproveTap: () => controller.onApproveRepairTap(card),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSectionHeader({
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Row(
            children: [
              Text(
                AppConstants.seeAll.tr,
                style: TextStyle(
                  fontSize: 12.5,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
              SizedBox(width: screenWidth * 0.01),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: ColorConstants.grey888,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildVehicleCard(CustomerVehicleCard card) {
    final List<String> stages = <String>[
      'Diagnosis',
      'Approve',
      'Repairing',
      'Testing',
      'Completed',
    ];

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenWidth * 0.04,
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
                  color: ColorConstants.primaryBtnLightColor,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  card.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.primaryBtnColor,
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
                      child: card.jobCard.workRequestedImageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: card.jobCard.workRequestedImageUrl,
                                fit: BoxFit.cover,
                                width: screenWidth * 0.14,
                                height: screenWidth * 0.14,
                                placeholder: (_, __) => Icon(
                                  Icons.directions_car_outlined,
                                  color: ColorConstants.grey888,
                                  size: screenWidth * 0.08,
                                ),
                                errorWidget: (_, __, ___) => Icon(
                                  Icons.directions_car_outlined,
                                  color: ColorConstants.grey888,
                                  size: screenWidth * 0.08,
                                ),
                              ),
                            )
                          : Icon(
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
                buildStageTimeline(stages, card.currentStageIndex),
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
                  'Currently under repair at shree auto garage',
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

  Widget buildStageTimeline(List<String> stages, int currentIndex) {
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
                              final bool segmentCompleted =
                                  index < currentIndex;
                              return SizedBox(
                                width: smallDotSize,
                                height: smallDotSize,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: segmentCompleted
                                        ? ColorConstants.primaryBtnColor
                                        : ColorConstants.primaryBtnMediumLightColor,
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
                      left: (segmentWidth * (index + 0.5)) - (bigDotSize / 2),
                      width: bigDotSize,
                      height: bigDotSize,
                      child: Container(
                        width: bigDotSize,
                        height: bigDotSize,
                        decoration: BoxDecoration(
                          color: index <= currentIndex
                              ? ColorConstants.primaryBtnColor
                              : ColorConstants.primaryBtnMediumLightColor,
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
                  color: isCompleted
                      ? ColorConstants.black
                      : ColorConstants.grey888,
                  fontFamily: FontConstant.archivoRegular,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget buildEmptyState() {
    final double imageSize = screenWidth * 0.4;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: screenHeight * 0.18),
      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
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
              SizedBox(height: screenHeight * 0.02),
              Text(
                AppConstants.noInformationYet.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInlineEmptyState(String title) {
    final double imageSize = screenWidth * 0.28;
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
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 18,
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
              fontSize: 15,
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
