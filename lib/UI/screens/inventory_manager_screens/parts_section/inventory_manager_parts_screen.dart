import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_text_field.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/common_icon_button.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_inventory_card.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/widgets/inventory_manager_sidebar.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

import 'inventory_manager_parts_controller.dart';

class InventoryManagerPartsScreen extends GetView<InventoryManagerPartsController> {
  const InventoryManagerPartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InventoryManagerPartsController>(
      init: InventoryManagerPartsController(),
      builder: (InventoryManagerPartsController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: 'Parts',
            bottomHeight: screenHeight * 0.09,
            bottomChild: controller.isSearchVisible
                ? AppTextField(
                    controller: controller.searchController,
                    hintText: 'Search parts, codes, vendors',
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
                        'All Parts',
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
                    itemCount: controller.filteredParts.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: screenWidth * 0.03,
                      mainAxisSpacing: screenHeight * 0.016,
                      childAspectRatio: 0.84,
                    ),
                    itemBuilder: (_, int index) {
                      final InventoryManagerPartRecord part =
                          controller.filteredParts[index];
                      return GestureDetector(
                        onTap: () => controller.onOpenPartDetails(part),
                        child: InventoryManagerInventoryCard(
                          item: controller.partCardItem(part),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.012),
                PrimaryActionButton(
                  onPressed: controller.onOpenAddPart,
                  text: 'Add new part',
                  icon: const Icon(
                    Icons.add_rounded,
                    color: ColorConstants.white,
                  ),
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

  Widget _buildProfileAvatar(InventoryManagerPartsController controller) {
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

  Future<void> _showSidebar(InventoryManagerPartsController controller) {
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
              selectedItem: InventoryManagerSidebarItem.parts,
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
}
