import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/UI/screens/upload_image_to_job_section/upload_image_to_job_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:get/get.dart';

class UploadImageToJobScreen extends GetView<UploadImageToJobController> {
  const UploadImageToJobScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UploadImageToJobController>(
      builder: (UploadImageToJobController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: AppBar(
            backgroundColor: ColorConstants.backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            shadowColor: Colors.black.withValues(alpha: 0.2),
            title: Text(
              'Upload image to job',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
              ),
            ),
            actions: [
              _buildFilterButton(controller),
              SizedBox(width: screenWidth * 0.04),
            ],
          ),
          body: Column(
            children: [
              _buildSearchBar(controller),
              Expanded(
                child: Stack(
                  children: [
                    if (controller.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (controller.filteredJobCards.isEmpty)
                      _buildEmptyState(
                        isSearchActive:
                            controller.searchController.text.isNotEmpty,
                      )
                    else
                      _buildJobCardsList(controller),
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

  Widget _buildSearchBar(UploadImageToJobController controller) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.05,
        screenHeight * 0.012,
        screenWidth * 0.05,
        screenHeight * 0.018,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E2E2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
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
            color: Colors.black,
            fontFamily: FontConstant.archivoMedium,
          ),
          decoration: InputDecoration(
            hintText: 'Search job card, customer, vehicle',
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
              vertical: screenHeight * 0.018,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton(UploadImageToJobController controller) {
    return GestureDetector(
      onTap: () => _showFilterPopup(controller),
      child: Icon(
        Icons.filter_list,
        color: ColorConstants.black,
        size: screenHeight * 0.025,
      ),
    );
  }

  void _showFilterPopup(UploadImageToJobController controller) {
    showDialog(
      context: Get.context!,
      barrierColor: Colors.transparent,
      builder: (context) => Stack(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(color: Colors.transparent),
          ),
          Positioned(
            top: screenHeight * 0.08,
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFilterOption('All', controller),
                    _buildFilterOption('Today', controller),
                    _buildFilterOption('Pending', controller),
                    _buildFilterOption('On working', controller),
                    _buildFilterOption('Completed', controller),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(
    String title,
    UploadImageToJobController controller,
  ) {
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

  Widget _buildEmptyState({bool isSearchActive = false}) {
    final double imageSize = screenWidth * 0.4;
    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.12),
      child: Center(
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
                  ? 'No matching job cards'
                  : 'No Job Cards Available',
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
    );
  }

  Widget _buildJobCardsList(UploadImageToJobController controller) {
    return ListView.builder(
      padding: EdgeInsets.only(
        left: screenWidth * 0.06,
        right: screenWidth * 0.06,
        top: screenWidth * 0.04,
        bottom: screenHeight * 0.12,
      ),
      itemCount: controller.filteredJobCards.length,
      itemBuilder: (context, index) {
        final JobCard jobCard = controller.filteredJobCards[index];
        return _buildJobCard(jobCard, controller);
      },
    );
  }

  Widget _buildJobCard(JobCard jobCard, UploadImageToJobController controller) {
    return GestureDetector(
      onTap: () => controller.onJobCardTap(jobCard),
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.015),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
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
                      jobCard.status,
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
              child: Divider(
                color: ColorConstants.greyE8,
                thickness: 1,
                height: 1,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: screenWidth * 0.12,
                    height: screenWidth * 0.12,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD2D2D2),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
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

  Widget _buildFloatingBottomNavigationBar(
    UploadImageToJobController controller,
  ) {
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
            color: Colors.black.withValues(alpha: 0.3),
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
            onTap: controller.onHomeTap,
            barHeight: barHeight,
          ),
          _buildBottomNavItem(
            assetPath: ImageConstants.navScanPngIcon,
            fallbackIcon: Icons.qr_code_scanner_rounded,
            isActive: true,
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
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.transparent,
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
