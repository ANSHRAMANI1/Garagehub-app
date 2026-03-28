import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_job_inventory_card.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_sidebar.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'inventory_manager_job_base_inventory_controller.dart';

class InventoryManagerJobBaseInventoryScreen
    extends GetView<InventoryManagerJobBaseInventoryController> {
  const InventoryManagerJobBaseInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InventoryManagerJobBaseInventoryController>(
      init: InventoryManagerJobBaseInventoryController(),
      builder: (InventoryManagerJobBaseInventoryController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: AppConstants.inventoryManagerJobBaseInventoryTitle,
            bottomHeight: screenHeight * 0.09,
            bottomChild: controller.isSearchVisible
                ? AppTextField(
                    controller: controller.searchController,
                    hintText:
                        AppConstants.inventoryManagerJobBaseInventorySearchHint,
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
                        AppConstants.inventoryManagerJobBaseInventoryHeading,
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
                    itemCount: controller.filteredRequestedJobCards.length,
                    itemBuilder: (_, int index) {
                      final JobBasedInventoryItem item =
                          controller.filteredRequestedJobCards[index];
                      return GestureDetector(
                        onTap: () => controller.onOpenJobCardDetails(item),
                        child: InventoryManagerJobInventoryCard(item: item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar(
    InventoryManagerJobBaseInventoryController controller,
  ) {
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
    InventoryManagerJobBaseInventoryController controller,
  ) {
    return showGeneralDialog<void>(
      context: Get.context!,
      barrierDismissible: true,
      barrierLabel: AppConstants.inventoryManagerSidebarBarrierLabel,
      barrierColor: ColorConstants.blackWithAlpha35,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (BuildContext context, _, __) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return InventoryManagerSidebar(
              selectedItem: InventoryManagerSidebarItem.jobBaseInventory,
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
        final Animation<Offset> offsetAnimation =
            Tween<Offset>(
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
    final String initial = userName.trim().isEmpty
        ? 'I'
        : userName.trim()[0].toUpperCase();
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
