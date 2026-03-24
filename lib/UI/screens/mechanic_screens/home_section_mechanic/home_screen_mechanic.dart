import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'home_controller_mechanic.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// HOME SCREEN
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (HomeController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
resizeToAvoidBottomInset: false,
          // ── AppBar ──
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(screenHeight * 0.16),
            child: _buildHomeAppBar(controller),
          ),

          // ── Body ──
          body: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    if (controller.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (controller.filteredJobCards.isEmpty)
                      RefreshIndicator(
                        onRefresh: controller.refreshData,
                        child: _buildEmptyState(
                          isSearchActive:
                              controller.searchController.text.isNotEmpty,
                        ),
                      )
                    else
                      RefreshIndicator(
                        onRefresh: controller.refreshData,
                        child: _buildJobCardsList(controller),
                      ),
                    Positioned(
                      bottom: screenHeight * 0.02,
                      left: screenWidth * 0.05,
                      right: screenWidth * 0.05,
                      child: _buildFloatingBottomNavigationBar(controller),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeAppBar(HomeController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            screenWidth * 0.05,
            screenHeight * 0.012,
            screenWidth * 0.05,
            screenHeight * 0.012,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    controller.isUploadImageMode
                        ? AppConstants.uploadImageToJobTitle.tr
                        : AppConstants.homeTitle.tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoBold,
                    ),
                  ),
                  _buildFilterButton(controller),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              _buildAppBarSearchField(controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarSearchField(HomeController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha06,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        style: TextStyle(
          fontSize: 14.5,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoMedium,
        ),
        decoration: InputDecoration(
          hintText: AppConstants.searchHintText.tr,
          hintStyle: TextStyle(
            fontSize: 14,
            color: ColorConstants.grey888,
            fontFamily: FontConstant.archivoRegular,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: ColorConstants.grey888,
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
                    color: ColorConstants.grey888,
                    size: screenHeight * 0.022,
                  ),
                ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.02,
            vertical: screenHeight * 0.012,
          ),
        ),
      ),
    );
  }

  // ── Filter Button ──
  Widget _buildFilterButton(HomeController controller) {
    return GestureDetector( 
      onTap: () => _showFilterPopup(controller),
      child: Icon(
        Icons.filter_list,
        color: ColorConstants.black,
        size: screenHeight * 0.025,
      ),
    );
  }

  // ── Filter Popup ──
  void _showFilterPopup(HomeController controller) {
    showDialog(
      context: Get.context!,
      barrierColor: ColorConstants.transparent,
      builder: (context) => Stack(
        children: [
          // Transparent barrier
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(color: ColorConstants.transparent),
          ),
          // Filter popup positioned near the filter button
          Positioned(
            top: screenHeight * 0.08, // Below appbar
            right: screenWidth * 0.04,
            child: Theme(
              data: Theme.of(Get.context!).copyWith(
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                hoverColor: Colors.transparent,
              ),
              child: Container(
                width: screenWidth * 0.4,
                decoration: BoxDecoration(
                  color: ColorConstants.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstants.blackWithAlpha15,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFilterOption(AppConstants.filterAll.tr, controller),
                    _buildFilterOption(AppConstants.filterToday.tr, controller),
                    _buildFilterOption(AppConstants.filterPending.tr, controller),
                    _buildFilterOption(AppConstants.filterOnWorking.tr, controller),
                    _buildFilterOption(AppConstants.filterCompleted.tr, controller),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(String title, HomeController controller) {
    return GestureDetector(
      onTap: () {
        Navigator.of(Get.context!).pop();
        controller.selectFilter(title);
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.015,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: ColorConstants.black,
            fontSize: 14,
            fontFamily: FontConstant.archivoMedium,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  // ── Empty State ──
  Widget _buildEmptyState({bool isSearchActive = false}) {
    final double imageSize = screenWidth * 0.4;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        top: screenHeight * 0.18,
        bottom: screenHeight * 0.12,
      ),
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
                isSearchActive
                    ? AppConstants.noMatchingJobCards
                    : AppConstants.noJobCardsAvailable,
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

  // ── Job Cards List ──
  Widget _buildJobCardsList(HomeController controller) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        left: screenWidth * 0.06,
        right: screenWidth * 0.06,
        top: screenWidth * 0.04,
        bottom: screenHeight * 0.12, // Extra padding for floating nav
      ),
      itemCount: controller.filteredJobCards.length,
      itemBuilder: (context, index) {
        final jobCard = controller.filteredJobCards[index];
        return _buildJobCard(jobCard, controller);
      },
    );
  }

  // ── Job Card ──
  Widget _buildJobCard(JobCard jobCard, HomeController controller) {
    return GestureDetector(
      onTap: () => controller.onJobCardTap(jobCard),
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.015),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ColorConstants.blackWithAlpha15,
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            // Header with Job ID and Status
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    jobCard.jobId,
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
                      jobCard.statusLabel,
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
            ),

            // Divider
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
              child: Divider(
                color: ColorConstants.greyE8,
                thickness: 1,
                height: 1,
              ),
            ),

            // Customer Info Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Circle Avatar
                  Container(
                    width: screenWidth * 0.12,
                    height: screenWidth * 0.12,
                    decoration: BoxDecoration(
                      color: ColorConstants.greyD2,
                      shape: BoxShape.circle,
                    ),
                    child: jobCard.imageUrl.isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: jobCard.imageUrl,
                              fit: BoxFit.cover,
                              width: screenWidth * 0.12,
                              height: screenWidth * 0.12,
                              placeholder: (_, __) => Icon(
                                Icons.image_outlined,
                                color: ColorConstants.grey888,
                                size: screenWidth * 0.05,
                              ),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.image_outlined,
                                color: ColorConstants.grey888,
                                size: screenWidth * 0.05,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.image_outlined,
                            color: ColorConstants.grey888,
                            size: screenWidth * 0.05,
                          ),
                  ),
                  SizedBox(width: screenWidth * 0.03),

                  // Customer Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jobCard.customerName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoMedium,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.004),
                        Text(
                          jobCard.vehicleNumber,
                          style: TextStyle(
                            fontSize: 14,
                            color: ColorConstants.grey888,
                            fontFamily: FontConstant.archivoRegular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),

                  // Price and date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(height: screenHeight * 0.028),
                      Text(
                        jobCard.price,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoBold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.006),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: ColorConstants.grey888,
                          ),
                          SizedBox(width: screenWidth * 0.015),
                          Text(
                            jobCard.date,
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorConstants.grey888,
                              fontFamily: FontConstant.archivoRegular,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Floating Bottom Navigation Bar ──
  Widget _buildFloatingBottomNavigationBar(HomeController controller) {
    final double barWidth = screenWidth * 0.90;
    final double barHeight = barWidth * 0.19;

    return Container(
      width: barWidth,
      height: barHeight,
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.025),
      decoration: BoxDecoration(
        color: ColorConstants.black,
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha30,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildBottomNavItem(
            assetPath: ImageConstants.navHomePngIcon,
            fallbackIcon: Icons.home,
            isActive: !controller.isUploadImageMode,
            onTap: controller.onHomeTap,
            barHeight: barHeight,
          ),
          _buildBottomNavItem(
            assetPath: ImageConstants.navScanPngIcon,
            fallbackIcon: Icons.qr_code_scanner_rounded,
            isActive: controller.isUploadImageMode,
            onTap: controller.onScanTap,
            barHeight: barHeight,
          ),
          _buildBottomNavItem(
            assetPath: ImageConstants.navNotificationPngIcon,
            fallbackIcon: Icons.notifications_outlined,
            onTap: controller.onNotificationTap,
            barHeight: barHeight,
          ),
          _buildBottomNavItem(
            assetPath: ImageConstants.navProfilePngIcon,
            fallbackIcon: Icons.person_outline,
            onTap: controller.onProfileTap,
            barHeight: barHeight,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem({
    required String assetPath,
    required IconData fallbackIcon,
    required VoidCallback onTap,
    required double barHeight,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: screenWidth * 0.14,
        height: double.infinity,
        child: Center(
          child: Container(
            width: barHeight * 0.62,
            height: barHeight * 0.62,
            decoration: BoxDecoration(
              color: isActive
                  ? ColorConstants.whiteWithAlpha12
                  : ColorConstants.transparent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Image.asset(
              assetPath,
              width: barHeight * 0.28,
              height: barHeight * 0.28,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                fallbackIcon,
                color: isActive ? Colors.white : ColorConstants.greyBB,
                size: screenHeight * 0.027,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
