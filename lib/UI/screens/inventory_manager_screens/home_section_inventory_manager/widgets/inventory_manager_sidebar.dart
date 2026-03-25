import 'package:flutter/material.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';

class InventoryManagerSidebar extends StatelessWidget {
  const InventoryManagerSidebar({
    super.key,
    required this.selectedItem,
    required this.onItemTap,
    required this.onDismiss,
  });

  final InventoryManagerSidebarItem selectedItem;
  final ValueChanged<InventoryManagerSidebarItem> onItemTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final List<_SidebarEntry> items = <_SidebarEntry>[
      const _SidebarEntry(
        item: InventoryManagerSidebarItem.home,
        icon: Icons.home_outlined,
        label: 'Home',
      ),
      const _SidebarEntry(
        item: InventoryManagerSidebarItem.parts,
        icon: Icons.handyman_outlined,
        label: 'Parts',
      ),
      const _SidebarEntry(
        item: InventoryManagerSidebarItem.vendor,
        icon: Icons.group_outlined,
        label: 'Vendor',
      ),
      const _SidebarEntry(
        item: InventoryManagerSidebarItem.purchaseOrders,
        icon: Icons.receipt_long_outlined,
        label: 'Purchase orders',
      ),
      const _SidebarEntry(
        item: InventoryManagerSidebarItem.jobBaseInventory,
        icon: Icons.badge_outlined,
        label: 'Job base inventory',
      ),
      const _SidebarEntry(
        item: InventoryManagerSidebarItem.profile,
        icon: Icons.account_circle_outlined,
        label: 'Profile',
      ),
    ];

    return Material(
      color: ColorConstants.transparent,
      child: SafeArea(
        child: Row(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(left: screenWidth * 0.05),
              child: Container(
                width: screenWidth * 0.23,
                constraints: BoxConstraints(minHeight: screenHeight * 0.5),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.022,
                  vertical: screenHeight * 0.02,
                ),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryBtnColor,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: ColorConstants.blackWithAlpha30,
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: items
                      .map(
                        (_SidebarEntry entry) => Padding(
                          padding:
                              EdgeInsets.only(bottom: screenHeight * 0.012),
                          child: _InventoryManagerSidebarButton(
                            icon: entry.icon,
                            label: entry.label,
                            isSelected: selectedItem == entry.item,
                            onTap: () => onItemTap(entry.item),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDismiss,
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryManagerSidebarButton extends StatelessWidget {
  const _InventoryManagerSidebarButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: screenHeight * 0.06,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withValues(alpha: 0.06) : null,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.42),
                    width: 1.2,
                  )
                : null,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: isSelected
                      ? Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: ColorConstants.white,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        )
                      : const SizedBox(width: 6, height: 6),
                ),
              ),
              Expanded(
                child: Icon(
                  icon,
                  color: ColorConstants.white,
                  size: screenHeight * 0.03,
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarEntry {
  const _SidebarEntry({
    required this.item,
    required this.icon,
    required this.label,
  });

  final InventoryManagerSidebarItem item;
  final IconData icon;
  final String label;
}
