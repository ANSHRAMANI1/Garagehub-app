import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/home_section_receptionist/home_receptionist_controller.dart';
import 'package:garage_hub/UI/screens/home_section_receptionist/widgets/receptionist_bottom_nav.dart';
import 'package:garage_hub/UI/screens/home_section_receptionist/widgets/receptionist_recent_card.dart';
import 'package:garage_hub/UI/screens/home_section_receptionist/widgets/receptionist_section_header.dart';
import 'package:garage_hub/UI/screens/home_section_receptionist/widgets/receptionist_stat_card.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/constants/image_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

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
            : barWidth * 0.19;
        final double searchBarHeight = screenHeight * 0.052;
        final double searchOverlap = searchBarHeight * 0.55;
        final bool isJobCardSection =
            controller.currentSection == ReceptionistHomeSection.jobCard;

        return Scaffold(
          backgroundColor: ColorConstants.sectionBgGrey,
          resizeToAvoidBottomInset: false,
          appBar: isJobCardSection
              ? _buildJobCardAppBar(controller)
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
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(60)),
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
                        onTap: () => Get.toNamed(
                          RoutesConstants.notificationsScreen,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      _buildHeaderIcon(
                        isActive: controller.currentSection ==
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

  PreferredSizeWidget _buildJobCardAppBar(
    HomeReceptionistController controller,
  ) {
    return AppBar(
      backgroundColor: ColorConstants.backgroundColor,
      surfaceTintColor: ColorConstants.transparent,
      elevation: 3,
      shadowColor: ColorConstants.blackWithAlpha15,
      scrolledUnderElevation: 3,
      title: Text(
        AppConstants.jobCardText.tr,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoBold,
        ),
      ),
      actions: [
        IconButton(
          onPressed: controller.onJobCardSearchTap,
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
    final Color resolvedBgColor = bgColor ??
        (isActive ? ColorConstants.black : ColorConstants.white);
    final Color resolvedIconColor = iconColor ??
        (isActive ? ColorConstants.white : ColorConstants.black);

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
        child: Icon(
          icon,
          color: resolvedIconColor,
          size: screenWidth * 0.032,
        ),
      ),
    );
  }

  Widget _buildSearchField(HomeReceptionistController controller) {
    final double fieldWidth = screenWidth * 0.6;
    final double fieldHeight = screenHeight * 0.062;
    final double iconSize = fieldHeight * 0.9;
    final double iconOverlap = iconSize * 0.55;
    final double searchFieldBodyWidth = fieldWidth - iconOverlap;
    final double searchFieldBodyLeft =
        (fieldWidth - searchFieldBodyWidth) / 2;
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
            left: iconSize-(iconSize/10),

            top: 0,
            bottom: 0,
            child: Container(
              width: fieldWidth-iconSize,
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
              Expanded(
                child: _buildStatCard(controller.stats[0], controller),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: _buildStatCard(controller.stats[1], controller),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.018),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(controller.stats[2], controller),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: _buildStatCard(controller.stats[3], controller),
              ),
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
    final String valueText =
        item.titleKey == AppConstants.totalEarningText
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
      height: screenHeight * 0.185,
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
            showStatusBadge: item.statusLabel.toLowerCase() !=
                AppConstants.rejectedStatusText.tr.toLowerCase(),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: screenWidth * 0.03),
        itemCount: controller.filteredJobCards.length,
      ),
    );
  }

  Widget _buildRecentBillingCards(HomeReceptionistController controller) {
    return SizedBox(
      height: screenHeight * 0.185,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final ReceptionistBillingItem item =
              controller.filteredBillingItems[index];
          return ReceptionistRecentCard(
            idText: item.idKey.tr,
            statusText: item.statusKey.tr,
            statusTextColor: item.statusTone.textColor,
            statusBackgroundColor: item.statusTone.backgroundColor,
            customerName: item.customerNameKey.tr,
            vehicleNumber: item.vehicleNumberKey.tr,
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
        return ListView(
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
        );
      case ReceptionistHomeSection.jobCard:
        return _buildJobCardSection(
          controller,
          barHeight: barHeight,
        );
      case ReceptionistHomeSection.customer:
        return _buildPlaceholderSection(
          title: AppConstants.customerText.tr,
          padding: contentPadding,
        );
      case ReceptionistHomeSection.inventory:
        return _buildPlaceholderSection(
          title: AppConstants.inventoryText.tr,
          padding: contentPadding,
        );
      case ReceptionistHomeSection.billing:
        return _buildPlaceholderSection(
          title: AppConstants.billingText.tr,
          padding: contentPadding,
        );
      case ReceptionistHomeSection.earnings:
        return _buildPlaceholderSection(
          title: AppConstants.earningsText.tr,
          padding: contentPadding,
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
            child: jobCards.isEmpty
                ? _buildJobCardEmptyState()
                : _buildJobCardList(controller, jobCards),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCardEmptyState() {
    final double imageSize = screenWidth * 0.4;
    return Center(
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
    );
  }

  Widget _buildJobCardList(
    HomeReceptionistController controller,
    List<ReceptionistJobCardItem> jobCards,
  ) {
    return ListView.builder(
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
              padding: EdgeInsets.symmetric(horizontal:screenWidth * 0.028,vertical: screenHeight*0.010),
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
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenWidth * 0.04),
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

  Widget _buildCreateJobCardButton(
    HomeReceptionistController controller,
  ) {
    final double buttonHeight = screenHeight * 0.045;
    final double circleSize = buttonHeight;
    final double overlap = circleSize * 0.15;
    final double horizontalPadding = screenWidth * 0.035;

    return GestureDetector(
      onTap: controller.onCreateJobCardTap,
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
                  AppConstants.createJobCardText.tr,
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

  Widget _buildPlaceholderSection({
    required String title,
    required EdgeInsetsGeometry padding,
  }) {
    return Padding(
      padding: padding,
      child: Column(
        children: [
          SizedBox(height: screenHeight * 0.06),
          Container(
            width: screenWidth * 0.7,
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.06,
              vertical: screenHeight * 0.03,
            ),
            decoration: BoxDecoration(
              color: ColorConstants.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: ColorConstants.blackWithAlpha08,
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.layers_outlined,
                  size: screenHeight * 0.05,
                  color: ColorConstants.grey888,
                ),
                SizedBox(height: screenHeight * 0.012),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoBold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: screenHeight * 0.008),
                Text(
                  'Screen content will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
