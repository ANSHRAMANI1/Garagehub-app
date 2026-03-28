import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_reorderable_grid_view/widgets/widgets.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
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
        final double barWidth = screenWidth * 0.85;
        final bool isTablet = screenWidth >= 700;
        final double barHeight = isTablet
            ? math.min(screenHeight * 0.078, 80)
            : math.min(screenHeight * 0.078, 80);
        final bool useCompactAppBar =
            controller.currentSection == ReceptionistHomeSection.jobCard ||
            controller.currentSection == ReceptionistHomeSection.customer ||
            controller.currentSection == ReceptionistHomeSection.inventory ||
            controller.currentSection == ReceptionistHomeSection.billing ||
            controller.currentSection == ReceptionistHomeSection.earnings;

        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          resizeToAvoidBottomInset: false,
          appBar: useCompactAppBar
              ? _buildSectionAppBar(controller)
              : _buildHomeAppBar(controller),
          body: Stack(
            fit: StackFit.expand,
            children: [
              _buildSectionBody(controller, barHeight: barHeight),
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

  PreferredSizeWidget _buildHomeAppBar(HomeReceptionistController controller) {
    final double avatarSize = screenWidth * 0.085;
    final double profileIconSize = screenWidth * 0.045;

    return CommonAppBar(
      title: '',
      showBackButton: false,
      toolbarHeight: kToolbarHeight + (screenHeight * 0.03),
      titleChild: GestureDetector(
        onTap: () => Get.toNamed(RoutesConstants.profileScreen),
        child: Row(
          children: <Widget>[
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: const BoxDecoration(
                color: ColorConstants.primaryBtnLightColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline,
                color: ColorConstants.primaryBtnColor,
                size: profileIconSize,
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    controller.userName.isEmpty
                        ? AppConstants.defaultUserNameText.tr
                        : controller.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      color: ColorConstants.black,
                      fontFamily: FontConstant.archivoBold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.002),
                  Text(
                    AppConstants.receptionistText.tr,
                    style: TextStyle(
                      fontSize: 12,
                      color: ColorConstants.grey888,
                      fontFamily: FontConstant.archivoRegular,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomHeight: screenHeight * 0.09,
      bottomChild: _buildSectionSearchField(controller),
      actionItems: <CommonAppBarAction>[
        CommonAppBarAction(
          icon: Icons.settings_outlined,
          onTap: controller.onDropdownSettingsTap,
        ),
        CommonAppBarAction(
          icon: Icons.notifications_outlined,
          onTap: () => Get.toNamed(RoutesConstants.notificationsScreen),
        ),
        CommonAppBarAction(
          icon: Icons.home_outlined,
          onTap: controller.onHomeTap,
          backgroundColor: ColorConstants.primaryBtnColor,
          borderColor: ColorConstants.primaryBtnColor,
          iconColor: ColorConstants.white,
        ),
      ],
    );
  }

  PreferredSizeWidget _buildSectionAppBar(
    HomeReceptionistController controller,
  ) {
    if (controller.currentSection == ReceptionistHomeSection.jobCard ||
        controller.currentSection == ReceptionistHomeSection.customer ||
        controller.currentSection == ReceptionistHomeSection.inventory ||
        controller.currentSection == ReceptionistHomeSection.billing ||
        controller.currentSection == ReceptionistHomeSection.earnings) {
      return CommonAppBar(
        title: controller.currentSection == ReceptionistHomeSection.customer
            ? AppConstants.customersTitleText.tr
            : controller.currentSection == ReceptionistHomeSection.inventory
            ? AppConstants.inventoryText.tr
            : controller.currentSection == ReceptionistHomeSection.billing
            ? AppConstants.billingAndPaymentTitleText.tr
            : controller.currentSection == ReceptionistHomeSection.earnings
            ? AppConstants.earningsText.tr
            : AppConstants.jobCardText.tr,
        showBackButton: false,
        toolbarHeight: kToolbarHeight + (screenHeight * 0.02),
        bottomHeight: controller.isSectionSearchVisible
            ? screenHeight * 0.09
            : 0,
        bottomChild: controller.isSectionSearchVisible
            ? _buildSectionSearchField(controller)
            : null,
        actionItems: <CommonAppBarAction>[
          CommonAppBarAction(
            icon: controller.isSectionSearchVisible
                ? Icons.close_rounded
                : Icons.search_rounded,
            onTap: controller.currentSection == ReceptionistHomeSection.customer
                ? controller.onCustomerSearchTap
                : controller.currentSection == ReceptionistHomeSection.inventory
                ? controller.onInventorySearchTap
                : controller.currentSection == ReceptionistHomeSection.billing
                ? controller.onBillingSearchTap
                : controller.currentSection == ReceptionistHomeSection.earnings
                ? controller.onEarningsSearchTap
                : controller.onJobCardSearchTap,
          ),
          CommonAppBarAction(
            icon: Icons.home_outlined,
            onTap: controller.onHomeTap,
          ),
        ],
      );
    }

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

  Widget _buildSectionSearchField(HomeReceptionistController controller) {
    if (controller.isClosed) {
      return const SizedBox.shrink();
    }

    return AppTextField(
      controller: controller.searchController,
      hintText: AppConstants.searchHintText.tr,
      onChanged: controller.onSearchChanged,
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
                size: screenHeight * 0.024,
              ),
            ),
      height: screenHeight * 0.06,
    );
  }

  Future<void> _showSectionFilterPopup({
    required BuildContext buttonContext,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) async {
    final RenderBox button = buttonContext.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Navigator.of(buttonContext).overlay!.context.findRenderObject()!
            as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final String? selected = await showMenu<String>(
      context: buttonContext,
      position: position,
      color: ColorConstants.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ColorConstants.primaryBtnLightColor),
      ),
      items: options
          .map(
            (String option) => PopupMenuItem<String>(
              value: option,
              child: Text(
                option,
                style: TextStyle(
                  color: option == selectedValue
                      ? ColorConstants.primaryBtnColor
                      : ColorConstants.black,
                  fontSize: 14,
                  fontFamily: FontConstant.archivoMedium,
                ),
              ),
            ),
          )
          .toList(),
    );

    if (selected != null) {
      onSelected(selected);
    }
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
    required double barHeight,
  }) {
    final EdgeInsetsGeometry homeContentPadding = EdgeInsets.fromLTRB(
      0,
      screenHeight * 0.022,
      0,
      barHeight + screenHeight * 0.05,
    );

    switch (controller.currentSection) {
      case ReceptionistHomeSection.home:
        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: homeContentPadding,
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
        return _buildEarningsSection(controller, barHeight: barHeight);
    }
  }

  Widget _buildJobCardSection(
    HomeReceptionistController controller, {
    required double barHeight,
  }) {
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
            children: <Widget>[
              Row(
                children: <Widget>[
                  Builder(
                    builder: (BuildContext context) => IconButton(
                      onPressed: () => _showSectionFilterPopup(
                        buttonContext: context,
                        options: const <String>[
                          'All',
                          'Pending',
                          'On Working',
                          'Completed',
                        ],
                        selectedValue: controller.selectedJobCardFilter,
                        onSelected: controller.setJobCardFilter,
                      ),
                      icon: Icon(
                        Icons.tune_rounded,
                        size: screenHeight * 0.026,
                        color: ColorConstants.primaryBtnColor,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(
                        minWidth: screenWidth * 0.1,
                        minHeight: screenWidth * 0.1,
                      ),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.01),
                  _buildJobCardViewToggle(controller),
                ],
              ),
              _buildCreateJobCardButton(controller),
            ],
          ),
          SizedBox(height: screenHeight * 0.018),
          Expanded(
            child: GetBuilder<HomeReceptionistController>(
              id: HomeReceptionistController.jobCardCanvasUpdateId,
              builder: (HomeReceptionistController controller) {
                final List<ReceptionistJobCardItem> jobCards =
                    controller.displayedJobCards;
                return RefreshIndicator(
                  onRefresh: controller.refreshData,
                  child: jobCards.isEmpty
                      ? _buildJobCardEmptyState()
                      : _buildJobCardList(controller, jobCards: jobCards),
                );
              },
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
    HomeReceptionistController controller, {
    required List<ReceptionistJobCardItem> jobCards,
  }) {
    if (controller.isJobCardCanvasView) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double availableWidth = constraints.maxWidth;
          int crossAxisCount = 2;
          if (availableWidth >= 1100) {
            crossAxisCount = 3;
          } else if (availableWidth < 640) {
            crossAxisCount = 1;
          }

          return _buildReorderableJobCardGrid(
            controller,
            jobCards: jobCards,
            crossAxisCount: crossAxisCount,
          );
        },
      );
    }

    if (controller.canReorderJobCards) {
      return ReorderableListView.builder(
        padding: EdgeInsets.only(bottom: screenHeight * 0.02),
        buildDefaultDragHandles: false,
        proxyDecorator: (Widget child, int index, Animation<double> animation) {
          return AnimatedBuilder(
            animation: animation,
            builder: (BuildContext context, Widget? _) {
              final double elevation = Tween<double>(
                begin: 0,
                end: 10,
              ).evaluate(animation);
              return Material(
                color: Colors.transparent,
                elevation: elevation,
                borderRadius: BorderRadius.circular(18),
                shadowColor: ColorConstants.blackWithAlpha06,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: child,
                ),
              );
            },
          );
        },
        itemCount: jobCards.length,
        onReorder: controller.reorderJobCards,
        itemBuilder: (BuildContext context, int index) {
          final ReceptionistJobCardItem item = jobCards[index];
          return Container(
            key: ValueKey<String>('job-card-${item.jobCard.id}'),
            margin: EdgeInsets.only(bottom: screenHeight * 0.01),
            child: _buildJobCardItem(item, controller, reorderIndex: index),
          );
        },
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: screenHeight * 0.02),
      itemCount: jobCards.length,
      itemBuilder: (BuildContext context, int index) {
        return Container(
          margin: EdgeInsets.only(bottom: screenHeight * 0.01),
          child: _buildJobCardItem(jobCards[index], controller),
        );
      },
    );
  }

  Widget _buildReorderableJobCardGrid(
    HomeReceptionistController controller, {
    required List<ReceptionistJobCardItem> jobCards,
    required int crossAxisCount,
  }) {
    return ReorderableBuilder<ReceptionistJobCardItem>(
      scrollController: controller.jobCardGridScrollController,
      onReorder:
          (
            ReorderedListFunction<ReceptionistJobCardItem>
            reorderedListFunction,
          ) {
            final List<ReceptionistJobCardItem> reorderedItems =
                reorderedListFunction(
                  List<ReceptionistJobCardItem>.from(jobCards),
                );
            controller.persistJobCardOrder(reorderedItems);
          },
      builder: (List<Widget> children) {
        return GridView(
          key: controller.jobCardGridViewKey,
          controller: controller.jobCardGridScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: screenHeight * 0.02),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: screenWidth * 0.03,
            mainAxisSpacing: screenHeight * 0.014,
            childAspectRatio: crossAxisCount == 1 ? 2.2 : 1.68,
          ),
          children: children,
        );
      },
      children: List<Widget>.generate(jobCards.length, (int index) {
        final ReceptionistJobCardItem item = jobCards[index];
        return KeyedSubtree(
          key: ValueKey<String>('grid-job-card-${item.jobCard.id}'),
          child: _buildJobCardItem(item, controller, isCanvasView: true),
        );
      }),
    );
  }

  Widget _buildJobCardItem(
    ReceptionistJobCardItem item,
    HomeReceptionistController controller, {
    int? reorderIndex,
    bool isCanvasView = false,
  }) {
    final double outerPadding = isCanvasView
        ? screenWidth * 0.032
        : screenWidth * 0.04;
    final double imageSize = isCanvasView
        ? math.min(screenWidth, 600) * 0.12
        : screenWidth * 0.07;
    final double titleFontSize = isCanvasView ? 18 : 20;
    final double customerFontSize = isCanvasView ? 16 : 18;
    final double metaFontSize = isCanvasView ? 14 : 16;
    final double amountFontSize = isCanvasView ? 18 : 20;

    return GestureDetector(
      onTap: () => controller.onJobCardItemTap(item),
      child: Container(
        decoration: BoxDecoration(
          color: ColorConstants.white,
          borderRadius: BorderRadius.circular(18),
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.028,
                vertical: screenHeight * 0.010,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w700,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoBold,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.03,
                          vertical: screenHeight * 0.008,
                        ),
                        decoration: BoxDecoration(
                          color: ColorConstants.primaryBtnLightColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: ColorConstants.grey7F,
                            fontFamily: FontConstant.archivoRegular,
                          ),
                        ),
                      ),
                      if (reorderIndex != null) ...<Widget>[
                        SizedBox(width: screenWidth * 0.01),
                        ReorderableDragStartListener(
                          index: reorderIndex,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.01,
                            ),
                            child: Icon(
                              Icons.drag_handle_rounded,
                              color: ColorConstants.grey888,
                              size: screenWidth * 0.06,
                            ),
                          ),
                        ),
                      ] else if (isCanvasView &&
                          controller.canArrangeJobCards) ...<Widget>[
                        SizedBox(width: screenWidth * 0.01),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.01,
                          ),
                          child: Icon(
                            Icons.drag_handle_rounded,
                            color: ColorConstants.grey888,
                            size: screenWidth * 0.06,
                          ),
                        ),
                      ],
                    ],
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
                horizontal: outerPadding,
                vertical: outerPadding,
              ),
              child: _buildJobCardListBody(
                item,
                controller,
                imageSize: imageSize,
                customerFontSize: customerFontSize,
                metaFontSize: metaFontSize,
                amountFontSize: amountFontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobCardListBody(
    ReceptionistJobCardItem item,
    HomeReceptionistController controller, {
    required double imageSize,
    required double customerFontSize,
    required double metaFontSize,
    required double amountFontSize,
  }) {
    return Row(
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
    );
  }

  Widget _buildJobCardViewToggle(HomeReceptionistController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ColorConstants.greyE8),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _buildJobCardViewToggleButton(
            icon: Icons.view_list_rounded,
            isSelected: !controller.isJobCardCanvasView,
            onTap: () => controller.setJobCardView(false),
          ),
          _buildJobCardViewToggleButton(
            icon: Icons.dashboard_customize_rounded,
            isSelected: controller.isJobCardCanvasView,
            onTap: () => controller.setJobCardView(true),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCardViewToggleButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.028,
          vertical: screenHeight * 0.008,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorConstants.primaryBtnColor
              : ColorConstants.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Icon(
          icon,
          size: screenHeight * 0.023,
          color: isSelected
              ? ColorConstants.white
              : ColorConstants.primaryBtnColor,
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
              Builder(
                builder: (BuildContext context) => IconButton(
                  onPressed: () => _showSectionFilterPopup(
                    buttonContext: context,
                    options: const <String>['All', 'Approved', 'Rejected'],
                    selectedValue: controller.selectedBillingFilter,
                    onSelected: controller.setBillingFilter,
                  ),
                  icon: Icon(
                    Icons.tune_rounded,
                    color: ColorConstants.primaryBtnColor,
                    size: screenHeight * 0.026,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: screenWidth * 0.1,
                    minHeight: screenWidth * 0.1,
                  ),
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
            ],
          ),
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
                      color: ColorConstants.primaryBtnLightColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline,
                      color: ColorConstants.primaryBtnColor,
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
              Builder(
                builder: (BuildContext context) => IconButton(
                  onPressed: () => _showSectionFilterPopup(
                    buttonContext: context,
                    options: const <String>['All', 'Male', 'Female'],
                    selectedValue: controller.selectedCustomerFilter,
                    onSelected: controller.setCustomerFilter,
                  ),
                  icon: Icon(
                    Icons.tune_rounded,
                    size: screenHeight * 0.026,
                    color: ColorConstants.primaryBtnColor,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: screenWidth * 0.1,
                    minHeight: screenWidth * 0.1,
                  ),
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
            ],
          ),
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
          borderRadius: BorderRadius.circular(18),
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.028,
                vertical: screenHeight * 0.010,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    controller.customerLabel(item),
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
                      color: ColorConstants.primaryBtnLightColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      AppConstants.customerText.tr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: ColorConstants.primaryBtnColor,
                        fontFamily: FontConstant.archivoRegular,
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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            child: _buildInventoryTabBar(controller),
          ),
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
                Builder(
                  builder: (BuildContext context) => IconButton(
                    onPressed: () => _showSectionFilterPopup(
                      buttonContext: context,
                      options:
                          controller.selectedInventoryTab ==
                              ReceptionistInventoryTab.part
                          ? const <String>[
                              'All',
                              'Out stock',
                              'Low stock',
                              'In stock',
                            ]
                          : controller.selectedInventoryTab ==
                                ReceptionistInventoryTab.vendor
                          ? const <String>['All', 'Available']
                          : const <String>[
                              'All',
                              'In Transit',
                              'Completed',
                              'Pending',
                              'Cancelled',
                            ],
                      selectedValue: controller.selectedInventoryFilter,
                      onSelected: controller.setInventoryFilter,
                    ),
                    icon: Icon(
                      Icons.tune_rounded,
                      color: ColorConstants.primaryBtnColor,
                      size: screenHeight * 0.026,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: screenWidth * 0.1,
                      minHeight: screenWidth * 0.1,
                    ),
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorConstants.primaryBtnBorderColor),
      ),
      child: Row(
        children: tabs.map((ReceptionistInventoryTab tab) {
          final bool isSelected = controller.selectedInventoryTab == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.onInventoryTabChanged(tab),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.014,
                    horizontal: screenWidth * 0.01,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConstants.primaryBtnColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    controller.inventoryTabLabel(tab),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected
                          ? ColorConstants.white
                          : ColorConstants.grey7F,
                      fontFamily: FontConstant.archivoMedium,
                      fontWeight: FontWeight.w500,
                    ),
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
    final ReceptionistStatusTone stockTone = _inventoryStockTone(item.status);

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
                      color: isPartTab
                          ? stockTone.backgroundColor
                          : ColorConstants.greyF5,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isPartTab
                            ? stockTone.textColor
                            : ColorConstants.grey888,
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
                    child: isPartTab
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                    label: 'Stock',
                                    value: item.primaryMeta,
                                    emphasize: true,
                                    valueColor: stockTone.textColor,
                                  ),
                                  SizedBox(height: screenHeight * 0.008),
                                  _buildInventoryMetaRow(
                                    label: 'Price',
                                    value: controller.formatCurrency(
                                      item.amount,
                                    ),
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
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                    label: 'Email',
                                    value: item.primaryMeta,
                                  ),
                                  SizedBox(height: screenHeight * 0.008),
                                  _buildInventoryMetaRow(
                                    label: 'Mobile no.',
                                    value: item.amount.toString(),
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
          ],
        ),
      ),
    );
  }

  ReceptionistStatusTone _inventoryStockTone(String status) {
    final String normalizedStatus = status.toLowerCase();
    if (normalizedStatus.contains('out')) {
      return const ReceptionistStatusTone(
        backgroundColor: ColorConstants.redDF0,
        textColor: ColorConstants.red745,
      );
    }
    if (normalizedStatus.contains('low')) {
      return const ReceptionistStatusTone(
        backgroundColor: ColorConstants.primaryBtnLightColor,
        textColor: ColorConstants.primaryBtnColor,
      );
    }
    return const ReceptionistStatusTone(
      backgroundColor: Color(0xFFEAF8EF),
      textColor: ColorConstants.green448,
    );
  }

  Widget _buildInventoryMetaRow({
    required String label,
    required String value,
    IconData? leadingIcon,
    bool emphasize = false,
    Color? valueColor,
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
            color:
                valueColor ??
                (emphasize ? ColorConstants.black : ColorConstants.grey888),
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
                  color: ColorConstants.primaryBtnColor,
                  borderRadius: BorderRadius.circular(buttonHeight / 2),
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstants.blackWithAlpha06,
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
                    color: ColorConstants.primaryBtnTextColor,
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
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstants.blackWithAlpha06,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.add,
                  size: screenHeight * 0.02,
                  color: ColorConstants.primaryBtnTextColor,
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
                metric.title == 'Pending collection'
                    ? Icons.trending_down_rounded
                    : Icons.trending_up_rounded,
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

  Widget _buildRecentPaymentsPanel(HomeReceptionistController controller) {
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
                    color: ColorConstants.primaryBtnColor,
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
          _buildPaymentSummaryRow(
            controller,
            title: 'Collected',
            amount: controller.totalPaidAmount(),
          ),
          SizedBox(height: screenHeight * 0.012),
          _buildPaymentSummaryRow(
            controller,
            title: 'Outstanding',
            amount: controller.totalPendingAmount(),
          ),
          SizedBox(height: screenHeight * 0.02),
          if (controller.filteredEarningItems.isEmpty)
            Text(
              'No completed job cards yet',
              style: TextStyle(
                fontSize: 13,
                color: ColorConstants.grey888,
                fontFamily: FontConstant.archivoRegular,
              ),
            )
          else
            ...controller.filteredEarningItems.map(
              (ReceptionistEarningItem item) =>
                  _buildPaymentRow(controller, item),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryRow(
    HomeReceptionistController controller, {
    required String title,
    required int amount,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          controller.formatCurrency(amount),
          style: TextStyle(
            fontSize: 16,
            color: ColorConstants.black,
            fontFamily: FontConstant.archivoBold,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentRow(
    HomeReceptionistController controller,
    ReceptionistEarningItem record,
  ) {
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
              color: ColorConstants.primaryBtnLightColor,
              shape: BoxShape.circle,
              border: Border.all(color: ColorConstants.primaryBtnLightColor),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: ColorConstants.primaryBtnColor,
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
                  '${record.id} • ${record.vehicleNumber}',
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
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.022,
                    vertical: screenHeight * 0.006,
                  ),
                  decoration: BoxDecoration(
                    color: record.statusTone.backgroundColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    controller.earningStatusLabel(record.paymentStatus),
                    style: TextStyle(
                      fontSize: 12,
                      color: record.statusTone.textColor,
                      fontFamily: FontConstant.archivoMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.006),
                Text(
                  controller.earningSubtitle(record),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: ColorConstants.grey888,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
              child: PopupMenuButton<String>(
              tooltip: 'Edit payment status',
              onSelected: (String value) async {
                switch (value) {
                  case 'paid_cash':
                    await controller.updateEarningPaymentStatus(
                      record,
                      status: 'paid',
                      paymentMethod: 'Cash',
                    );
                    break;
                  case 'paid_card':
                    await controller.updateEarningPaymentStatus(
                      record,
                      status: 'paid',
                      paymentMethod: 'Card',
                    );
                    break;
                  case 'paid_upi':
                    await controller.updateEarningPaymentStatus(
                      record,
                      status: 'paid',
                      paymentMethod: 'UPI',
                    );
                    break;
                  case 'unpaid':
                    await controller.updateEarningPaymentStatus(
                      record,
                      status: 'unpaid',
                    );
                    break;
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'paid_cash',
                  child: Text('Mark paid by Cash'),
                ),
                const PopupMenuItem<String>(
                  value: 'paid_card',
                  child: Text('Mark paid by Card'),
                ),
                const PopupMenuItem<String>(
                  value: 'paid_upi',
                  child: Text('Mark paid by UPI'),
                ),
                const PopupMenuItem<String>(
                  value: 'unpaid',
                  child: Text('Mark as unpaid'),
                ),
              ],
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.022,
                  vertical: screenHeight * 0.01,
                ),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: screenHeight * 0.018,
                      color: ColorConstants.primaryBtnColor,
                    ),
                    SizedBox(width: screenWidth * 0.01),
                    Text(
                      'Edit',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: ColorConstants.primaryBtnColor,
                        fontFamily: FontConstant.archivoMedium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              controller.formatCurrency(record.amount),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: ColorConstants.black,
                fontFamily: FontConstant.archivoBold,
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
        color: ColorConstants.primaryBtnLightColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        color: ColorConstants.primaryBtnColor,
        size: screenWidth * 0.024,
      ),
    );
  }

  BoxDecoration _earningsCardDecoration() {
    return BoxDecoration(
      color: ColorConstants.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: ColorConstants.primaryBtnLightColor),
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
