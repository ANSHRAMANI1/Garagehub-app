import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_sidebar.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'inventory_manager_vendors_controller.dart';

class InventoryManagerVendorsScreen extends GetView<InventoryManagerVendorsController> {
  const InventoryManagerVendorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InventoryManagerVendorsController>(
      init: InventoryManagerVendorsController(),
      builder: (InventoryManagerVendorsController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: 'Vendor',
            bottomHeight: screenHeight * 0.09,
            bottomChild: controller.isSearchVisible
                ? AppTextField(
                    controller: controller.searchController,
                    hintText: 'Search vendors, ids, contact person',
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
          body: Padding(
            padding: EdgeInsets.fromLTRB(
              screenWidth * 0.05,
              screenHeight * 0.022,
              screenWidth * 0.05,
              screenHeight * 0.02,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'All Vendors',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants.black,
                          fontFamily: FontConstant.archivoBold,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.tune_rounded,
                      size: screenHeight * 0.026,
                      color: ColorConstants.black,
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.018),
                Expanded(
                  child: GridView.builder(
                    itemCount: controller.filteredVendors.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: screenWidth * 0.03,
                      mainAxisSpacing: screenHeight * 0.016,
                      childAspectRatio: 0.83,
                    ),
                    itemBuilder: (_, int index) {
                      final InventoryManagerVendorRecord vendor =
                          controller.filteredVendors[index];
                      return GestureDetector(
                        onTap: () => controller.onOpenVendorDetails(vendor),
                        child: _VendorCard(vendor: vendor),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                PrimaryActionButton(
                  onPressed: controller.onOpenAddVendor,
                  text: 'Add vendor',
                  icon: const Icon(Icons.add_rounded, color: ColorConstants.white),
                  borderRadius: 12,
                  backgroundColor: ColorConstants.primaryBtnColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar(InventoryManagerVendorsController controller) {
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

  Future<void> _showSidebar(InventoryManagerVendorsController controller) {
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
              selectedItem: InventoryManagerSidebarItem.vendor,
              onDismiss: () => Navigator.of(context).pop(),
              onItemTap: (InventoryManagerSidebarItem item) {
                controller.onSidebarItemTap(item);
                setState(() {});
                if (item == InventoryManagerSidebarItem.profile) {
                  Navigator.of(context).pop();
                  controller.onOpenProfile();
                  return;
                }
                if (item == InventoryManagerSidebarItem.home) {
                  Navigator.of(context).pop();
                  controller.onOpenHome();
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
                }
              },
            );
          },
        );
      },
      transitionBuilder: (_, Animation<double> animation, __, Widget child) {
        final Animation<Offset> offsetAnimation = Tween<Offset>(
          begin: const Offset(-0.2, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offsetAnimation, child: child),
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
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({required this.vendor});

  final InventoryManagerVendorRecord vendor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenWidth * 0.42,
      padding: EdgeInsets.fromLTRB(
        screenWidth * 0.035,
        screenHeight * 0.014,
        screenWidth * 0.035,
        screenHeight * 0.014,
      ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            vendor.vendorName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              color: ColorConstants.grey7F,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.006),
          Text(
            vendor.categories.isEmpty ? 'No category assigned' : vendor.categories.first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              color: ColorConstants.grey9B,
              fontFamily: FontConstant.archivoRegular,
            ),
          ),
          SizedBox(height: screenHeight * 0.012),
          Expanded(
            child: Center(
              child: vendor.logoUrl.trim().isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.02,
                        vertical: screenHeight * 0.004,
                      ),
                      child: Image.network(
                        vendor.logoUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => _buildBrandFallback(),
                      ),
                    )
                  : _buildBrandFallback(),
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  vendor.contactPersonName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
              SizedBox(width: screenWidth * 0.02),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  vendor.statusLabel,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: ColorConstants.grey7F,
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

  Widget _buildBrandFallback() {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Container(
          width: screenWidth * 0.15,
          height: screenHeight * 0.085,
          decoration: BoxDecoration(
            color: ColorConstants.primaryBtnLightColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ColorConstants.primaryBtnMediumLightColor),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.storefront_rounded,
              size: screenHeight * 0.04,
              color: ColorConstants.primaryBtnColor,
            ),
            SizedBox(height: screenHeight * 0.006),
            Text(
              vendor.vendorId,
              style: TextStyle(
                fontSize: 11,
                color: ColorConstants.primaryBtnColor,
                fontFamily: FontConstant.archivoMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
