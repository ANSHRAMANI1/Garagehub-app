import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_inventory_card.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_job_inventory_card.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_section_header.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_sidebar.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_vendor_card.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'home_inventory_manager_controller.dart';

class HomeInventoryManagerScreen extends GetView<InventoryManagerHomeController> {
  const HomeInventoryManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InventoryManagerHomeController>(
      init: InventoryManagerHomeController(),
      builder: (InventoryManagerHomeController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: 'Home',
            bottomHeight: screenHeight * 0.09,
            bottomChild: controller.isSearchVisible
                ? AppTextField(
                    controller: controller.searchController,
                    hintText: 'Search inventory, jobs, vendors',
                    onChanged: controller.onSearchChanged,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.search,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: ColorConstants.greyBB,
                      size: screenHeight * 0.024,
                    ),
                    suffixIcon: controller.searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: controller.hideSearch,
                            icon: Icon(
                              Icons.close_rounded,
                              color: ColorConstants.greyBB,
                              size: screenHeight * 0.024,
                            ),
                          ),
                    height: screenHeight * 0.06,
                  )
                : null,
            leadingChild: CommonIconButton(
              onTap: () => _showSidebar(controller),
              icon: Icons.menu_rounded,
            ),
            actionItems: <CommonAppBarAction>[
              CommonAppBarAction(
                icon: controller.isSearchVisible
                    ? Icons.close_rounded
                    : Icons.search_rounded,
                onTap: controller.isSearchVisible
                    ? controller.hideSearch
                    : controller.showSearch,
              ),
              CommonAppBarAction(
                icon: Icons.notifications_none_rounded,
                onTap: controller.onOpenNotifications,
              ),
              CommonAppBarAction(
                child: _buildProfileAvatar(controller),
                onTap: controller.onOpenProfile,
                size: screenWidth * 0.1,
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
              ),
            ],
          ),
          body: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.05,
              screenHeight * 0.022,
              screenWidth * 0.05,
              screenHeight * 0.03,
            ),
            children: <Widget>[
              InventoryManagerSectionHeader(
                title: 'Inventory',
                onSeeAllTap: controller.onOpenParts,
              ),
              SizedBox(height: screenHeight * 0.012),
              _buildStockAlert(controller),
              SizedBox(height: screenHeight * 0.02),
              SizedBox(
                height: screenHeight * 0.19,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.filteredInventoryAlerts.length,
                  separatorBuilder: (_, __) =>
                      SizedBox(width: screenWidth * 0.03),
                  itemBuilder: (_, int index) => InventoryManagerInventoryCard(
                    item: controller.filteredInventoryAlerts[index],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.026),
              Divider(color: ColorConstants.greyE8, height: 1),
              SizedBox(height: screenHeight * 0.026),
              InventoryManagerSectionHeader(
                title: 'Job base inventory',
                onSeeAllTap: controller.onOpenJobBaseInventory,
              ),
              SizedBox(height: screenHeight * 0.016),
              ...controller.filteredJobBasedInventory.map(
                (JobBasedInventoryItem item) => GestureDetector(
                  onTap: () => controller.onOpenJobCardDetails(item),
                  child: InventoryManagerJobInventoryCard(item: item),
                ),
              ),
              SizedBox(height: screenHeight * 0.012),
              Divider(color: ColorConstants.greyE8, height: 1),
              SizedBox(height: screenHeight * 0.026),
              InventoryManagerSectionHeader(
                title: 'Vendor',
                onSeeAllTap: controller.onOpenVendors,
              ),
              SizedBox(height: screenHeight * 0.016),
              SizedBox(
                height: screenHeight * 0.165,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.filteredVendors.length,
                  separatorBuilder: (_, __) =>
                      SizedBox(width: screenWidth * 0.03),
                  itemBuilder: (_, int index) =>
                      InventoryManagerVendorCard(item: controller.filteredVendors[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar(InventoryManagerHomeController controller) {
    return Container(
      width: screenWidth * 0.1,
      height: screenWidth * 0.1,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ColorConstants.greyE8,
        border: Border.all(color: ColorConstants.greyE0),
      ),
      child: controller.profileImageUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                controller.profileImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _buildProfileFallback(controller.userName),
              ),
            )
          : _buildProfileFallback(controller.userName),
    );
  }

  Future<void> _showSidebar(InventoryManagerHomeController controller) {
    return showGeneralDialog<void>(
      context: Get.context!,
      barrierDismissible: true,
      barrierLabel: 'Inventory manager sidebar',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (BuildContext context, _, __) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return InventoryManagerSidebar(
              selectedItem: InventoryManagerSidebarItem.home,
              onDismiss: () => Navigator.of(context).pop(),
              onItemTap: (InventoryManagerSidebarItem item) {
                controller.onSidebarItemTap(item);
                setState(() {});
                if (item == InventoryManagerSidebarItem.profile) {
                  Navigator.of(context).pop();
                  controller.onOpenProfile();
                  return;
                }
                if (item == InventoryManagerSidebarItem.parts) {
                  Navigator.of(context).pop();
                  controller.onOpenParts();
                  return;
                }
                if (item == InventoryManagerSidebarItem.vendor) {
                  Navigator.of(context).pop();
                  controller.onOpenVendors();
                  return;
                }
                if (item == InventoryManagerSidebarItem.purchaseOrders) {
                  Navigator.of(context).pop();
                  controller.onOpenPurchaseOrders();
                  return;
                }
                if (item == InventoryManagerSidebarItem.jobBaseInventory) {
                  Navigator.of(context).pop();
                  controller.onOpenJobBaseInventory();
                  return;
                }
                if (item == InventoryManagerSidebarItem.home) {
                  Navigator.of(context).pop();
                }
              },
            );
          },
        );
      },
      transitionBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final Animation<Offset> offsetAnimation = Tween<Offset>(
          begin: const Offset(-0.2, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: offsetAnimation,
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildProfileFallback(String userName) {
    final String initial =
        userName.trim().isEmpty ? 'I' : userName.trim()[0].toUpperCase();
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ColorConstants.black,
          fontFamily: FontConstant.archivoBold,
        ),
      ),
    );
  }

  Widget _buildStockAlert(InventoryManagerHomeController controller) {
    return Row(
      children: <Widget>[
        Icon(
          Icons.info_outline,
          size: screenHeight * 0.02,
          color: ColorConstants.black87,
        ),
        SizedBox(width: screenWidth * 0.014),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 14,
                color: ColorConstants.grey7F,
                fontFamily: FontConstant.archivoRegular,
              ),
              children: <InlineSpan>[
                const TextSpan(text: 'Stock Alert : '),
                TextSpan(
                  text: '${controller.outOfStockCount} items',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
                const TextSpan(text: ' are currently out of stock.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
