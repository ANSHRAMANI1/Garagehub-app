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

import 'inventory_manager_purchase_orders_controller.dart';

class InventoryManagerPurchaseOrdersScreen
    extends GetView<InventoryManagerPurchaseOrdersController> {
  const InventoryManagerPurchaseOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InventoryManagerPurchaseOrdersController>(
      init: InventoryManagerPurchaseOrdersController(),
      builder: (InventoryManagerPurchaseOrdersController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: 'Purchase orders',
            bottomHeight: screenHeight * 0.09,
            bottomChild: controller.isSearchVisible
                ? AppTextField(
                    controller: controller.searchController,
                    hintText: 'Search purchase orders, vendor, part',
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
                        'All Purchase orders',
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
                  child: ListView.builder(
                    itemCount: controller.filteredOrders.length,
                    itemBuilder: (_, int index) {
                      final InventoryManagerPurchaseOrderRecord order =
                          controller.filteredOrders[index];
                      return GestureDetector(
                        onTap: () => controller.onOpenPurchaseOrderDetails(order),
                        child: _PurchaseOrderCard(order: order),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                PrimaryActionButton(
                  onPressed: controller.onOpenAddPurchaseOrder,
                  text: 'Add Purchase orders',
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

  Widget _buildProfileAvatar(InventoryManagerPurchaseOrdersController controller) {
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

  Future<void> _showSidebar(
    InventoryManagerPurchaseOrdersController controller,
  ) {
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
              selectedItem: InventoryManagerSidebarItem.purchaseOrders,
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

class _PurchaseOrderCard extends StatelessWidget {
  const _PurchaseOrderCard({required this.order});

  final InventoryManagerPurchaseOrderRecord order;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.014),
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.045,
        vertical: screenHeight * 0.016,
      ),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1D7CF)),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.purchaseNumber,
                  style: TextStyle(
                    fontSize: 16,
                    color: ColorConstants.grey8F,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
              Container(
                width: screenWidth * 0.27,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnLightColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  order.statusLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: ColorConstants.grey7F,
                    fontFamily: FontConstant.archivoMedium,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          Divider(height: 1, color: const Color(0xFFF0F0F0)),
          SizedBox(height: screenHeight * 0.01),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      order.vendorName,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: ColorConstants.grey7F,
                        fontFamily: FontConstant.archivoMedium,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.004),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.subdirectory_arrow_right_rounded,
                          size: 16,
                          color: ColorConstants.greyBB,
                        ),
                        Expanded(
                          child: Text(
                            order.partName,
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorConstants.greyBB,
                              fontFamily: FontConstant.archivoRegular,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.018),
                child: Text(
                  order.purchaseDate,
                  style: TextStyle(
                    fontSize: 13,
                    color: ColorConstants.grey8F,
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
}
