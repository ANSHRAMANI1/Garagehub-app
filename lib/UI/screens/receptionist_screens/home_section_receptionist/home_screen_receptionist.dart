import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/widgets/receptionist_bottom_nav.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/widgets/receptionist_recent_card.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/widgets/receptionist_section_header.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/home_section_receptionist/widgets/receptionist_stat_card.dart';
import 'package:get/get.dart';

import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/receptionist_home_models.dart';

import 'home_receptionist_controller.dart';

class HomeReceptionistScreen extends GetView<HomeReceptionistController> {
  const HomeReceptionistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeReceptionistController>(
      builder: (HomeReceptionistController controller) {
        final double appBarHeight = screenHeight * 0.13;
        final double barWidth = screenWidth * 0.85;
        final bool isTablet = screenWidth >= 700;
        final double barHeight = isTablet
            ? math.min(screenHeight * 0.078, 80)
            : math.min(screenHeight * 0.078, 80);
        final double searchBarHeight = screenHeight * 0.052;
        final double searchOverlap = searchBarHeight * 0.55;
        final bool useCompactAppBar =
            controller.currentSection == ReceptionistHomeSection.jobCard ||
            controller.currentSection == ReceptionistHomeSection.customer ||
            controller.currentSection == ReceptionistHomeSection.inventory ||
            controller.currentSection == ReceptionistHomeSection.billing ||
            controller.currentSection == ReceptionistHomeSection.earnings;

        return Scaffold(
          backgroundColor: ColorConstants.sectionBgGrey,
          resizeToAvoidBottomInset: false,
          appBar: useCompactAppBar
              ? _buildSectionAppBar(controller)
              : PreferredSize(
                  preferredSize: Size.fromHeight(appBarHeight),
                  child: _buildAppBar(
                    controller,
                    searchBarHeight: searchBarHeight,
                    searchOverlap: searchOverlap,
                  ),
                ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              _buildSectionBody(
                controller,
                searchOverlap: searchOverlap,
                barHeight: barHeight,
              ),
              Positioned(
                bottom: screenHeight * 0.02,
                left: (screenWidth - barWidth) / 2,
                child: ReceptionistBottomNavBar(
                  items: _navItems,
                  selectedIndex: controller.selectedNavIndex,
                  onTap: controller.onNavTap,
                  barWidth: barWidth,
                  barHeight: barHeight,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar(
    HomeReceptionistController controller, {
    required double searchBarHeight,
    required double searchOverlap,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: ColorConstants.white,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(60),
            ),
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
                screenWidth * 0.04,
                screenHeight * 0.014,
                screenWidth * 0.05,
                screenHeight * 0.014,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => Get.toNamed(RoutesConstants.profileScreen),
                    child: Row(
                      children: [
                        Container(
                          width: screenWidth * 0.085,
                          height: screenWidth * 0.085,
                          decoration: BoxDecoration(
                            color: ColorConstants.greyE8,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person_outline,
                            color: ColorConstants.grey888,
                            size: screenWidth * 0.05,
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              controller.userName.isEmpty
                                  ? AppConstants.defaultUserNameText.tr
                                  : controller.userName,
                              style: TextStyle(
                                fontSize: 26,
                                color: ColorConstants.black,
                                fontFamily: FontConstant.archivoBold,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.002),
                            Text(
                              AppConstants.receptionistText.tr,
                              style: TextStyle(
                                fontSize: 16,
                                color: ColorConstants.grey888,
                                fontFamily: FontConstant.archivoRegular,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _buildHeaderIcon(
                        icon: Icons.notifications_outlined,
                        bgColor: ColorConstants.sectionBgGrey,
                        onTap: () =>
                            Get.toNamed(RoutesConstants.notificationsScreen),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      _buildHeaderIcon(
                        isActive:
                            controller.currentSection ==
                            ReceptionistHomeSection.home,
                        icon: Icons.home_outlined,
                        onTap: controller.onHomeTap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: -searchOverlap,
          child: Center(
            child: SizedBox(
              height: searchBarHeight,
              child: _buildSearchField(controller),
            ),
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildSectionAppBar(
    HomeReceptionistController controller,
  ) {
    final bool isCustomerSection =
        controller.currentSection == ReceptionistHomeSection.customer;
    final bool isInventorySection =
        controller.currentSection == ReceptionistHomeSection.inventory;
    final bool isBillingSection =
        controller.currentSection == ReceptionistHomeSection.billing;
    final bool isEarningsSection =
        controller.currentSection == ReceptionistHomeSection.earnings;

    return AppBar(
      backgroundColor: ColorConstants.backgroundColor,
      surfaceTintColor: ColorConstants.transparent,
      elevation: 3,
      shadowColor: ColorConstants.blackWithAlpha15,
      scrolledUnderElevation: 3,
      title: Text(
        isCustomerSection
            ? AppConstants.customersTitleText.tr
            : isInventorySection
            ? AppConstants.inventoryText.tr
            : isBillingSection
            ? AppConstants.billingAndPaymentTitleText.tr
            : isEarningsSection
            ? AppConstants.earningsText.tr
            : AppConstants.jobCardText.tr,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoBold,
        ),
      ),
      actions: [
        IconButton(
          onPressed: isCustomerSection
              ? controller.onCustomerSearchTap
              : isInventorySection
              ? controller.onInventorySearchTap
              : isEarningsSection
              ? controller.onEarningsSearchTap
              : controller.onJobCardSearchTap,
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
    );
  }

  Widget _buildHeaderIcon({
    required IconData icon,
    required VoidCallback onTap,
    Color? bgColor,
    Color? iconColor,
    bool isActive = false,
  }) {
    final Color resolvedBgColor =
        bgColor ?? (isActive ? ColorConstants.black : ColorConstants.white);
    final Color resolvedIconColor =
        iconColor ?? (isActive ? ColorConstants.white : ColorConstants.black);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: screenWidth * 0.05,
        height: screenWidth * 0.05,
        decoration: BoxDecoration(
          color: resolvedBgColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: ColorConstants.blackWithAlpha06,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: resolvedIconColor, size: screenWidth * 0.032),
      ),
    );
  }

  Widget _buildSearchField(HomeReceptionistController controller) {
    final double fieldWidth = screenWidth * 0.6;
    final double fieldHeight = screenHeight * 0.062;
    final double iconSize = fieldHeight * 0.9;
    final double iconOverlap = iconSize * 0.55;
    final double searchFieldBodyWidth = fieldWidth - iconOverlap;
    final double searchFieldBodyLeft = (fieldWidth - searchFieldBodyWidth) / 2;
    final double iconLeft = searchFieldBodyLeft - (iconOverlap / 2);

    return SizedBox(
      width: fieldWidth,
      height: fieldHeight,
      child: Stack(
        clipBehavior: Clip.antiAliasWithSaveLayer,
        children: [
          Positioned(
            left: iconLeft,
            top: 0,
            bottom: 0,
            child: Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: ColorConstants.greyF5,

                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ColorConstants.blackWithAlpha08,
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.search,
                color: ColorConstants.black,
                size: screenHeight * 0.024,
              ),
            ),
          ),
          Positioned(
            left: iconSize - (iconSize / 10),

            top: 0,
            bottom: 0,
            child: Container(
              width: fieldWidth - iconSize,
              decoration: BoxDecoration(
                color: ColorConstants.greyF5,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: ColorConstants.blackWithAlpha06,
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
                style: TextStyle(
                  fontSize: 16,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoMedium,
                ),
                decoration: InputDecoration(
                  hintText: AppConstants.searchHintText.tr,
                  hintStyle: TextStyle(
                    fontSize: 16,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoRegular,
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
                            size: screenHeight * 0.024,
                          ),
                        ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenHeight * 0.014,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(HomeReceptionistController controller) {
    if (controller.stats.length < 4) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildStatCard(controller.stats[0], controller)),
              SizedBox(width: screenWidth * 0.03),
              Expanded(child: _buildStatCard(controller.stats[1], controller)),
            ],
          ),
          SizedBox(height: screenHeight * 0.018),
          Row(
            children: [
              Expanded(child: _buildStatCard(controller.stats[2], controller)),
              SizedBox(width: screenWidth * 0.03),
              Expanded(child: _buildStatCard(controller.stats[3], controller)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    ReceptionistStatItem item,
    HomeReceptionistController controller,
  ) {
    final String valueText = item.titleKey == AppConstants.totalEarningText
        ? controller.formatCurrency(item.value)
        : item.value.toString();

    return ReceptionistStatCard(
      title: item.titleKey.tr,
      value: valueText,
      subtitle: item.subtitleKey.tr,
      leadingIcon: item.leadingIcon,
      trailingIcon: item.trailingIcon,
    );
  }

  Widget _buildRecentJobCards(HomeReceptionistController controller) {
    final double imageSize = screenWidth * 0.24;
    if (controller.filteredJobCards.isEmpty) {
      return SizedBox(
        height: screenHeight * 0.185,
        child: Center(
          child: Image.asset(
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
        ),
      );
    }

    return SizedBox(
      height: screenHeight * 0.190,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final ReceptionistJobCardItem item =
              controller.filteredJobCards[index];
          return ReceptionistRecentCard(
            idText: item.id,
            statusText: item.statusLabel,
            statusTextColor: item.statusTone.textColor,
            statusBackgroundColor: item.statusTone.backgroundColor,
            customerName: item.customerName,
            vehicleNumber: item.vehicleNumber,
            amountText: controller.formatCurrency(item.amount),
            dateText: controller.formatDate(item.date),
            imageUrl: item.jobCard.workRequestedImageUrl,
            showStatusBadge:
                item.statusLabel.toLowerCase() !=
                AppConstants.rejectedStatusText.tr.toLowerCase(),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: screenWidth * 0.03),
        itemCount: controller.filteredJobCards.length,
      ),
    );
  }

  Widget _buildRecentBillingCards(HomeReceptionistController controller) {
    if (controller.filteredBillingItems.isEmpty) {
      return SizedBox(
        height: screenHeight * 0.185,
        child: Center(
          child: Text(
            AppConstants.noBillingAvailableText.tr,
            style: TextStyle(
              fontSize: 15,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoMedium,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: screenHeight * 0.185,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final ReceptionistBillingItem item =
              controller.filteredBillingItems[index];
          return ReceptionistRecentCard(
            idText: item.id,
            statusText: item.statusLabel,
            statusTextColor: item.statusTone.textColor,
            statusBackgroundColor: item.statusTone.backgroundColor,
            customerName: item.customerName,
            vehicleNumber: item.vehicleNumber,
            amountText: controller.formatCurrency(item.amount),
            dateText: controller.formatDate(item.date),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: screenWidth * 0.03),
        itemCount: controller.filteredBillingItems.length,
      ),
    );
  }

  List<ReceptionistNavItem> get _navItems => const <ReceptionistNavItem>[
    ReceptionistNavItem(
      icon: Icons.description_outlined,
      labelKey: AppConstants.jobCardText,
    ),
    ReceptionistNavItem(
      icon: Icons.people_alt_outlined,
      labelKey: AppConstants.customerText,
    ),
    ReceptionistNavItem(
      icon: Icons.inventory_2_outlined,
      labelKey: AppConstants.inventoryText,
    ),
    ReceptionistNavItem(
      icon: Icons.receipt_long_outlined,
      labelKey: AppConstants.billingText,
    ),
    ReceptionistNavItem(
      icon: Icons.account_balance_wallet_outlined,
      labelKey: AppConstants.earningsText,
    ),
  ];

  Widget _buildSectionBody(
    HomeReceptionistController controller, {
    required double searchOverlap,
    required double barHeight,
  }) {
    final EdgeInsetsGeometry contentPadding = EdgeInsets.only(
      top: searchOverlap + screenHeight * 0.022,
      bottom: barHeight + screenHeight * 0.05,
    );

    switch (controller.currentSection) {
      case ReceptionistHomeSection.home:
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: contentPadding,
            children: [
              _buildStatsGrid(controller),
              SizedBox(height: screenHeight * 0.022),
              ReceptionistSectionHeader(
                title: AppConstants.recentJobCardTitleText.tr,
                onSeeAllTap: controller.onSeeAllJobs,
              ),
              SizedBox(height: screenHeight * 0.014),
              _buildRecentJobCards(controller),
              SizedBox(height: screenHeight * 0.022),
              ReceptionistSectionHeader(
                title: AppConstants.recentBillingPaymentTitleText.tr,
                onSeeAllTap: controller.onSeeAllBilling,
              ),
              SizedBox(height: screenHeight * 0.014),
              _buildRecentBillingCards(controller),
            ],
          ),
        );
      case ReceptionistHomeSection.jobCard:
        return _buildJobCardSection(controller, barHeight: barHeight);
      case ReceptionistHomeSection.customer:
        return _buildCustomerSection(controller, barHeight: barHeight);
      case ReceptionistHomeSection.inventory:
        return _buildInventorySection(controller, barHeight: barHeight);
      case ReceptionistHomeSection.billing:
        return _buildBillingSection(controller, barHeight: barHeight);
      case ReceptionistHomeSection.earnings:
        return _buildEarningsSection(
          controller,
          barHeight: barHeight,
        );
    }
  }

  Widget _buildJobCardSection(
    HomeReceptionistController controller, {
    required double barHeight,
  }) {
    final List<ReceptionistJobCardItem> jobCards = controller.jobCards;
    final EdgeInsetsGeometry sectionPadding = EdgeInsets.fromLTRB(
      screenWidth * 0.05,
      screenHeight * 0.02,
      screenWidth * 0.05,
      barHeight + screenHeight * 0.05,
    );

    return Padding(
      padding: sectionPadding,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: controller.onJobCardFilterTap,
                icon: Icon(
                  Icons.tune_rounded,
                  color: ColorConstants.grey888,
                  size: screenHeight * 0.026,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(
                  minWidth: screenWidth * 0.1,
                  minHeight: screenWidth * 0.1,
                ),
              ),
              _buildCreateJobCardButton(controller),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshData,
              child: jobCards.isEmpty
                  ? _buildJobCardEmptyState()
                  : _buildJobCardList(controller, jobCards),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCardEmptyState() {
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
                AppConstants.noJobCardsAvailable.tr,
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

  Widget _buildJobCardList(
    HomeReceptionistController controller,
    List<ReceptionistJobCardItem> jobCards,
  ) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
      itemCount: jobCards.length,
      itemBuilder: (context, index) {
        final ReceptionistJobCardItem item = jobCards[index];
        return _buildJobCardItem(item, controller);
      },
    );
  }

  Widget _buildJobCardItem(
    ReceptionistJobCardItem item,
    HomeReceptionistController controller,
  ) {
    return GestureDetector(
      onTap: () => controller.onJobCardItemTap(item),
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.01),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(25),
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.028,
                vertical: screenHeight * 0.010,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.id,
                    style: TextStyle(
                      fontSize: 20,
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
                      item.statusLabel,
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
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.04,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: screenWidth * 0.07,
                    height: screenWidth * 0.07,
                    decoration: BoxDecoration(
                      color: ColorConstants.greyD2,
                      shape: BoxShape.circle,
                    ),
                    child: item.jobCard.workRequestedImageUrl.isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: item.jobCard.workRequestedImageUrl,
                              fit: BoxFit.cover,
                              width: screenWidth * 0.07,
                              height: screenWidth * 0.07,
                              placeholder: (_, __) => Icon(
                                Icons.image_outlined,
                                color: ColorConstants.grey888,
                                size: screenWidth * 0.034,
                              ),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.image_outlined,
                                color: ColorConstants.grey888,
                                size: screenWidth * 0.034,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.image_outlined,
                            color: ColorConstants.grey888,
                            size: screenWidth * 0.034,
                          ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.customerName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoMedium,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.004),
                        Text(
                          item.vehicleNumber,
                          style: TextStyle(
                            fontSize: 16,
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
                      SizedBox(height: screenHeight * 0.018),
                      Text(
                        controller.formatCurrency(item.amount),
                        style: TextStyle(
                          fontSize: 20,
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
                            size: 15,
                            color: ColorConstants.grey888,
                          ),
                          SizedBox(width: screenWidth * 0.015),
                          Text(
                            controller.formatDate(item.date),
                            style: TextStyle(
                              fontSize: 15,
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

  Widget _buildCreateJobCardButton(HomeReceptionistController controller) {
    return _buildSectionCreateButton(
      onTap: controller.onCreateJobCardTap,
      text: AppConstants.createJobCardText.tr,
    );
  }

  Widget _buildCreateEstimateButton(HomeReceptionistController controller) {
    return _buildSectionCreateButton(
      onTap: controller.onCreateEstimateTap,
      text: AppConstants.createEstimateText.tr,
    );
  }

  Widget _buildBillingSection(
    HomeReceptionistController controller, {
    required double barHeight,
  }) {
    final List<ReceptionistBillingItem> billingItems =
        controller.filteredBillingItems;
    final EdgeInsetsGeometry sectionPadding = EdgeInsets.fromLTRB(
      screenWidth * 0.05,
      screenHeight * 0.02,
      screenWidth * 0.05,
      barHeight + screenHeight * 0.05,
    );

    return Padding(
      padding: sectionPadding,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: controller.onJobCardFilterTap,
                icon: Icon(
                  Icons.tune_rounded,
                  color: ColorConstants.grey888,
                  size: screenHeight * 0.026,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(
                  minWidth: screenWidth * 0.1,
                  minHeight: screenWidth * 0.1,
                ),
              ),
              _buildCreateEstimateButton(controller),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshData,
              child: billingItems.isEmpty
                  ? _buildBillingEmptyState()
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                      itemCount: billingItems.length,
                      itemBuilder: (BuildContext context, int index) {
                        return _buildBillingItem(
                          billingItems[index],
                          controller,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingEmptyState() {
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
                AppConstants.noBillingAvailableText.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ]),
          ),

      ],
    );
  }

  Widget _buildBillingItem(
    ReceptionistBillingItem item,
    HomeReceptionistController controller,
  ) {
    return GestureDetector(
      onTap: () => controller.onBillingItemTap(item),
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.012),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(25),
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.028,
                vertical: screenHeight * 0.010,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.id,
                    style: TextStyle(
                      fontSize: 20,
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
                      color: item.statusTone.backgroundColor,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      item.statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: item.statusTone.textColor,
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
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.04,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: screenWidth * 0.07,
                    height: screenWidth * 0.07,
                    decoration: BoxDecoration(
                      color: ColorConstants.greyD2,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline,
                      color: ColorConstants.grey888,
                      size: screenWidth * 0.034,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.customerName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoMedium,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.004),
                        Text(
                          item.vehicleNumber,
                          style: TextStyle(
                            fontSize: 16,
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
                      SizedBox(height: screenHeight * 0.018),
                      Text(
                        controller.formatCurrency(item.amount),
                        style: TextStyle(
                          fontSize: 20,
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
                            size: 15,
                            color: ColorConstants.grey888,
                          ),
                          SizedBox(width: screenWidth * 0.015),
                          Text(
                            controller.formatDate(item.date),
                            style: TextStyle(
                              fontSize: 15,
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

  Widget _buildCustomerSection(
    HomeReceptionistController controller, {
    required double barHeight,
  }) {
    final List<ReceptionistCustomerItem> customers =
        controller.filteredCustomers;
    final EdgeInsetsGeometry sectionPadding = EdgeInsets.fromLTRB(
      screenWidth * 0.05,
      screenHeight * 0.02,
      screenWidth * 0.05,
      barHeight + screenHeight * 0.05,
    );

    return Padding(
      padding: sectionPadding,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: controller.onCustomerFilterTap,
                icon: Icon(
                  Icons.tune_rounded,
                  color: ColorConstants.grey888,
                  size: screenHeight * 0.026,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(
                  minWidth: screenWidth * 0.1,
                  minHeight: screenWidth * 0.1,
                ),
              ),
              _buildCreateCustomerButton(controller),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshData,
              child: customers.isEmpty
                  ? _buildCustomerEmptyState()
                  : _buildCustomerList(controller, customers),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerEmptyState() {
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
                AppConstants.noCustomersAvailableText.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: ColorConstants.grey888,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ]),
          ),

      ],
    );
  }

  Widget _buildCustomerList(
    HomeReceptionistController controller,
    List<ReceptionistCustomerItem> customers,
  ) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
      itemCount: customers.length,
      itemBuilder: (BuildContext context, int index) {
        final ReceptionistCustomerItem item = customers[index];
        return _buildCustomerItem(item, controller);
      },
    );
  }

  Widget _buildCustomerItem(
    ReceptionistCustomerItem item,
    HomeReceptionistController controller,
  ) {
    return GestureDetector(
      onTap: () => controller.onCustomerItemTap(item),
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.01),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(25),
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.028,
                vertical: screenHeight * 0.010,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  controller.customerLabel(item),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                  ),
                ),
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
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.04,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: screenWidth * 0.07,
                    height: screenWidth * 0.07,
                    decoration: BoxDecoration(
                      color: ColorConstants.greyD2,
                      shape: BoxShape.circle,
                    ),
                    child: item.photoUrl.isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: item.photoUrl,
                              fit: BoxFit.cover,
                              width: screenWidth * 0.07,
                              height: screenWidth * 0.07,
                              placeholder: (_, __) => Icon(
                                Icons.person_outline,
                                color: ColorConstants.grey888,
                                size: screenWidth * 0.034,
                              ),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.person_outline,
                                color: ColorConstants.grey888,
                                size: screenWidth * 0.034,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.person_outline,
                            color: ColorConstants.grey888,
                            size: screenWidth * 0.034,
                          ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.customerDisplayName(item),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoMedium,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.004),
                        Text(
                          item.vehicleNumber.isEmpty
                              ? AppConstants.noInformationYet.tr
                              : item.vehicleNumber,
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConstants.greyBB,
                            fontFamily: FontConstant.archivoRegular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCustomerMetaRow(
                        label: AppConstants.emailLabelText.tr,
                        value: controller.customerDisplayValue(item.email),
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      _buildCustomerMetaRow(
                        label: AppConstants.mobileNumberLabelText.tr,
                        value: controller.customerDisplayValue(
                          item.mobileNumber,
                        ),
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

  Widget _buildCustomerMetaRow({required String label, required String value}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label : ',
          style: TextStyle(
            fontSize: 11,
            color: ColorConstants.grey888,
            fontFamily: FontConstant.archivoRegular,
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: screenWidth * 0.22),
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCreateCustomerButton(HomeReceptionistController controller) {
    return _buildSectionCreateButton(
      onTap: controller.onCreateCustomerTap,
      text: AppConstants.addCustomerText.tr,
    );
  }

  Widget _buildInventorySection(
    HomeReceptionistController controller, {
    required double barHeight,
  }) {
    final EdgeInsetsGeometry sectionPadding = EdgeInsets.fromLTRB(
      screenWidth * 0.00,
      0,
      screenWidth * 0.00,
      barHeight + screenHeight * 0.05,
    );

    return Padding(
      padding: sectionPadding,
      child: Column(
        children: [
          _buildInventoryTabBar(controller),
          Padding(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.05,
              screenHeight * 0.016,
              screenWidth * 0.05,
              0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: controller.onInventoryFilterTap,
                  icon: Icon(
                    Icons.tune_rounded,
                    color: ColorConstants.grey888,
                    size: screenHeight * 0.026,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: screenWidth * 0.1,
                    minHeight: screenWidth * 0.1,
                  ),
                ),
                _buildSectionCreateButton(
                  onTap: controller.onCreateInventoryItemTap,
                  text: controller.inventoryActionLabel(),
                ),
              ],
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refreshData,
              child: _buildInventoryList(
                controller,
                controller.currentInventoryItems(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryTabBar(HomeReceptionistController controller) {
    final List<ReceptionistInventoryTab> tabs = ReceptionistInventoryTab.values;
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.white,
        boxShadow: [
          BoxShadow(
            color: ColorConstants.blackWithAlpha08,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: tabs.map((ReceptionistInventoryTab tab) {
          final bool isSelected = controller.selectedInventoryTab == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.onInventoryTabChanged(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.only(
                  top: screenHeight * 0.015,
                  bottom: screenHeight * 0.012,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? ColorConstants.black
                          : ColorConstants.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  controller.inventoryTabLabel(tab),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: isSelected
                        ? ColorConstants.black
                        : ColorConstants.grey888,
                    fontFamily: isSelected
                        ? FontConstant.archivoMedium
                        : FontConstant.archivoRegular,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInventoryList(
    HomeReceptionistController controller,
    List<ReceptionistInventoryItem> items,
  ) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.03,
        0,
        screenWidth * 0.03,
        screenHeight * 0.02,
      ),
      itemCount: items.length,
      itemBuilder: (BuildContext context, int index) {
        final ReceptionistInventoryItem item = items[index];
        return _buildInventoryCard(item, controller);
      },
    );
  }

  Widget _buildInventoryCard(
    ReceptionistInventoryItem item,
    HomeReceptionistController controller,
  ) {
    final bool isPartTab =
        controller.selectedInventoryTab == ReceptionistInventoryTab.part;

    return GestureDetector(
      onTap: () => controller.onInventoryItemTap(item),
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.012),
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(25),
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.028,
                vertical: screenHeight * 0.010,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.code,
                    style: TextStyle(
                      fontSize: 20,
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
                      item.status,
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
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.04,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: screenWidth * 0.07,
                    height: screenWidth * 0.07,
                    decoration: BoxDecoration(
                      color: ColorConstants.greyD2,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: isPartTab && item.imagePath.trim().isNotEmpty
                        ? (!kIsWeb
                            ? Image.file(
                                File(item.imagePath),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.inventory_2_outlined,
                                  color: ColorConstants.grey888,
                                  size: screenWidth * 0.034,
                                ),
                              )
                            : Image.network(
                                item.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.inventory_2_outlined,
                                  color: ColorConstants.grey888,
                                  size: screenWidth * 0.034,
                                ),
                              ))
                        : Icon(
                            isPartTab
                                ? Icons.inventory_2_outlined
                                : Icons.person_outline,
                            color: ColorConstants.grey888,
                            size: screenWidth * 0.034,
                          ),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants.black,
                            fontFamily: FontConstant.archivoMedium,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.004),
                        Text(
                          item.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: ColorConstants.greyBB,
                            fontFamily: FontConstant.archivoRegular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.02),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInventoryMetaRow(
                        label: isPartTab ? '' : 'Email',
                        value: item.primaryMeta,
                        leadingIcon: isPartTab
                            ? Icons.inventory_2_outlined
                            : null,
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      _buildInventoryMetaRow(
                        label: isPartTab ? '' : 'Mobile no.',
                        value: isPartTab
                            ? controller.formatCurrency(item.amount)
                            : item.amount.toString(),
                        emphasize: true,
                      ),
                      SizedBox(height: screenHeight * 0.008),
                      _buildInventoryMetaRow(
                        label: '',
                        value: item.secondaryMeta,
                        leadingIcon: Icons.calendar_today_outlined,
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

  Widget _buildInventoryMetaRow({
    required String label,
    required String value,
    IconData? leadingIcon,
    bool emphasize = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: 14, color: ColorConstants.grey888),
          SizedBox(width: screenWidth * 0.01),
        ],
        if (label.isNotEmpty)
          Text(
            '$label : ',
            style: TextStyle(
              fontSize: 11,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 16 : 11,
            color: emphasize ? ColorConstants.black : ColorConstants.grey888,
            fontFamily: emphasize
                ? FontConstant.archivoBold
                : FontConstant.archivoRegular,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCreateButton({
    required VoidCallback onTap,
    required String text,
  }) {
    final double buttonHeight = screenHeight * 0.045;
    final double circleSize = buttonHeight;
    final double overlap = circleSize * 0.15;
    final double horizontalPadding = screenWidth * 0.035;

    return GestureDetector(
      onTap: onTap,
      child: IntrinsicWidth(
        child: SizedBox(
          height: buttonHeight,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                margin: EdgeInsets.only(left: circleSize - overlap),
                height: buttonHeight,
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                decoration: BoxDecoration(
                  color: ColorConstants.black,
                  borderRadius: BorderRadius.circular(buttonHeight / 2),
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstants.blackWithAlpha15,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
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
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstants.blackWithAlpha15,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.add,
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

  Widget _buildEarningsSection(
    HomeReceptionistController controller, {
    required double barHeight,
  }) {
    final DateTime today = DateTime.now();
    final DateTime yesterday = today.subtract(const Duration(days: 1));
    final List<ReceptionistPaymentRecord> todayPayments =
        controller.paymentRecordsForDay(today);
    final List<ReceptionistPaymentRecord> yesterdayPayments =
        controller.paymentRecordsForDay(yesterday);

    return RefreshIndicator(
      onRefresh: controller.refreshData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          screenWidth * 0.03,
          screenHeight * 0.02,
          screenWidth * 0.03,
          barHeight + screenHeight * 0.06,
        ),
        children: [
          _buildEarningHeroCard(controller.earningMetrics.first),
          SizedBox(height: screenHeight * 0.014),
          Row(
            children: [
              Expanded(
                child: _buildEarningMetricCard(controller.earningMetrics[1]),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: _buildEarningMetricCard(controller.earningMetrics[2]),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.018),
          _buildRecentPaymentsPanel(
            controller,
            todayPayments: todayPayments,
            yesterdayPayments: yesterdayPayments,
            todayTotal: controller.paymentTotalForDay(today),
            yesterdayTotal: controller.paymentTotalForDay(yesterday),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningHeroCard(ReceptionistEarningMetric metric) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.035,
        vertical: screenHeight * 0.018,
      ),
      decoration: _earningsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildMetricIcon(metric.icon),
              SizedBox(width: screenWidth * 0.018),
              Expanded(
                child: Text(
                  metric.title,
                  style: TextStyle(
                    fontSize: 13,
                    color: ColorConstants.greyBB,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ),
              Icon(
                Icons.show_chart_rounded,
                color: ColorConstants.black,
                size: screenHeight * 0.018,
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.014),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                metric.value,
                style: TextStyle(
                  fontSize: 32,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Padding(
                padding: EdgeInsets.only(bottom: screenHeight * 0.004),
                child: Text(
                  metric.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: ColorConstants.greyBB,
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

  Widget _buildEarningMetricCard(ReceptionistEarningMetric metric) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.032,
        vertical: screenHeight * 0.016,
      ),
      decoration: _earningsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildMetricIcon(metric.icon),
              SizedBox(width: screenWidth * 0.016),
              Expanded(
                child: Text(
                  metric.title,
                  style: TextStyle(
                    fontSize: 13,
                    color: ColorConstants.greyBB,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ),
              Icon(
                metric.title == 'Total income'
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: ColorConstants.black,
                size: screenHeight * 0.017,
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Text(
            metric.value,
            style: TextStyle(
              fontSize: 30,
              color: ColorConstants.black,
              fontFamily: FontConstant.archivoBold,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: screenHeight * 0.002),
          Text(
            metric.subtitle,
            style: TextStyle(
              fontSize: 11,
              color: ColorConstants.greyBB,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPaymentsPanel(
    HomeReceptionistController controller, {
    required List<ReceptionistPaymentRecord> todayPayments,
    required List<ReceptionistPaymentRecord> yesterdayPayments,
    required int todayTotal,
    required int yesterdayTotal,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.03,
        screenHeight * 0.018,
        screenWidth * 0.03,
        screenHeight * 0.02,
      ),
      decoration: _earningsCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent payments',
                style: TextStyle(
                  fontSize: 22,
                  color: ColorConstants.black,
                  fontFamily: FontConstant.archivoBold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: controller.onExportEarningsTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.028,
                    vertical: screenHeight * 0.011,
                  ),
                  decoration: BoxDecoration(
                    color: ColorConstants.black,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.file_download_outlined,
                        size: screenHeight * 0.018,
                        color: ColorConstants.white,
                      ),
                      SizedBox(width: screenWidth * 0.012),
                      Text(
                        'Export list',
                        style: TextStyle(
                          fontSize: 12,
                          color: ColorConstants.white,
                          fontFamily: FontConstant.archivoMedium,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.018),
          _buildPaymentDaySection(
            controller,
            title: AppConstants. todayText.tr,
            totalAmount: todayTotal,
            records: todayPayments,
          ),
          SizedBox(height: screenHeight * 0.018),
          _buildPaymentDaySection(
            controller,
            title: AppConstants.yesterdayText.tr,
            totalAmount: yesterdayTotal,
            records: yesterdayPayments,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDaySection(
    HomeReceptionistController controller, {
    required String title,
    required int totalAmount,
    required List<ReceptionistPaymentRecord> records,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              controller.formatCurrency(totalAmount),
              style: TextStyle(
                fontSize: 17,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: screenHeight * 0.014),
        if (records.isEmpty)
          Text(
            'No payments available',
            style: TextStyle(
              fontSize: 13,
              color: ColorConstants.grey888,
              fontFamily: FontConstant.archivoRegular,
            ),
          )
        else
          ...records.map(
            (ReceptionistPaymentRecord record) =>
                _buildPaymentRow(controller, record),
          ),
      ],
    );
  }

  Widget _buildPaymentRow(
    HomeReceptionistController controller,
    ReceptionistPaymentRecord record,
  ) {
    final bool isPositive = record.amount >= 0;
    final Color amountColor =
        isPositive ? ColorConstants.black : ColorConstants.redError;

    return Container(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.012),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ColorConstants.greyE8, width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: screenWidth * 0.09,
            height: screenWidth * 0.09,
            decoration: BoxDecoration(
              color: ColorConstants.white,
              shape: BoxShape.circle,
              border: Border.all(color: ColorConstants.greyE8),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: ColorConstants.grey888,
              size: screenWidth * 0.04,
            ),
          ),
          SizedBox(width: screenWidth * 0.025),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.customerName,
                  style: TextStyle(
                    fontSize: 14,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: screenHeight * 0.003),
                Text(
                  record.timeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: ColorConstants.greyBB,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              record.paymentMethod,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoRegular,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              record.paymentStatus,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoRegular,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${isPositive ? '+' : '-'} ${controller.formatCurrency(record.amount.abs())}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: amountColor,
                fontFamily: FontConstant.archivoMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricIcon(IconData icon) {
    return Container(
      width: screenWidth * 0.038,
      height: screenWidth * 0.038,
      decoration: BoxDecoration(
        color: ColorConstants.greyF7,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        color: ColorConstants.grey888,
        size: screenWidth * 0.024,
      ),
    );
  }

  BoxDecoration _earningsCardDecoration() {
    return BoxDecoration(
      color: ColorConstants.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: ColorConstants.blackWithAlpha08,
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
