import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';

class InventoryManagerPurchaseOrdersController extends GetxController {
  String userName = 'Inventory Manager';
  String profileImageUrl = '';
  final InventoryService _inventoryService = InventoryService.to;
  StreamSubscription<List<PurchaseOrderRecordModel>>? _ordersSubscription;
  StreamSubscription<List<VendorRecordModel>>? _vendorsSubscription;
  StreamSubscription<List<PartRecordModel>>? _partsSubscription;

  InventoryManagerSidebarItem selectedSidebarItem =
      InventoryManagerSidebarItem.purchaseOrders;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearchVisible = false;

  final List<InventoryManagerPurchaseOrderRecord> orders =
      <InventoryManagerPurchaseOrderRecord>[];
  final List<VendorRecordModel> vendors = <VendorRecordModel>[];
  final List<PartRecordModel> parts = <PartRecordModel>[];

  @override
  void onInit() {
    super.onInit();
    selectedSidebarItem = InventoryManagerSidebarItem.purchaseOrders;
    _loadProfile();
    _listenOrders();
    _listenVendors();
    _listenParts();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    _vendorsSubscription?.cancel();
    _partsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  List<InventoryManagerPurchaseOrderRecord> get filteredOrders {
    if (searchQuery.trim().isEmpty) {
      return orders;
    }
    final String query = searchQuery.trim().toLowerCase();
    return orders.where((InventoryManagerPurchaseOrderRecord order) {
      return order.purchaseNumber.toLowerCase().contains(query) ||
          order.vendorName.toLowerCase().contains(query) ||
          order.partName.toLowerCase().contains(query) ||
          order.email.toLowerCase().contains(query) ||
          order.statusLabel.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _loadProfile() async {
    try {
      final UserProfileData profile = await ProfileService.to.getProfile();
      if (profile.name.trim().isNotEmpty) {
        userName = profile.name.trim();
      }
      profileImageUrl = profile.photoUrl.trim();
    } catch (_) {}
    update();
  }

  void _listenOrders() {
    _ordersSubscription?.cancel();
    _ordersSubscription = _inventoryService.watchPurchaseOrders().listen((
      List<PurchaseOrderRecordModel> records,
    ) {
      orders
        ..clear()
        ..addAll(records.map(_mapOrder));
      update();
    });
  }

  void _listenVendors() {
    _vendorsSubscription?.cancel();
    _vendorsSubscription = _inventoryService.watchVendors().listen((
      List<VendorRecordModel> records,
    ) {
      vendors
        ..clear()
        ..addAll(records);
      update();
    });
  }

  void _listenParts() {
    _partsSubscription?.cancel();
    _partsSubscription = _inventoryService.watchParts().listen((
      List<PartRecordModel> records,
    ) {
      parts
        ..clear()
        ..addAll(records);
      update();
    });
  }

  InventoryManagerPurchaseOrderRecord _mapOrder(PurchaseOrderRecordModel model) {
    final List<String> statuses = <String>['Completed', 'Cancel', 'Pending'];
    final int seed = model.code.hashCode.abs();
    return InventoryManagerPurchaseOrderRecord(
      documentId: model.documentId,
      purchaseNumber: model.code,
      purchaseDate: model.purchaseDate,
      vendorName: model.vendorName,
      mobileNumber: model.mobileNumber,
      email: model.email,
      address: model.address,
      manufacturerName: model.manufacturerName,
      partName: model.partName,
      price: model.price,
      quantity: model.quantity,
      amount: model.amount,
      statusLabel: statuses[seed % statuses.length],
    );
  }

  void onOpenProfile() {
    Get.toNamed(RoutesConstants.profileScreen);
  }

  void onOpenNotifications() {
    Get.toNamed(RoutesConstants.notificationsScreen);
  }

  void showSearch() {
    isSearchVisible = true;
    update();
  }

  void hideSearch() {
    isSearchVisible = false;
    searchQuery = '';
    searchController.clear();
    update();
  }

  void onSearchChanged(String value) {
    searchQuery = value;
    update();
  }

  void onSidebarItemTap(InventoryManagerSidebarItem item) {
    selectedSidebarItem = item;
    update();
  }

  void onOpenHome() {
    selectedSidebarItem = InventoryManagerSidebarItem.home;
    update();
    if (Get.isRegistered<InventoryManagerHomeController>()) {
      final InventoryManagerHomeController homeController =
          Get.find<InventoryManagerHomeController>();
      homeController.onSidebarItemTap(InventoryManagerSidebarItem.home);
    }
    Get.offNamed(RoutesConstants.homeInventoryManagerScreen);
  }

  void onOpenParts() {
    selectedSidebarItem = InventoryManagerSidebarItem.parts;
    update();
    Get.toNamed(RoutesConstants.inventoryManagerPartsScreen);
  }

  void onOpenVendors() {
    selectedSidebarItem = InventoryManagerSidebarItem.vendor;
    update();
    Get.toNamed(RoutesConstants.inventoryManagerVendorsScreen);
  }

  void onOpenPurchaseOrders() {
    selectedSidebarItem = InventoryManagerSidebarItem.purchaseOrders;
    update();
  }

  void onOpenJobBaseInventory() {
    selectedSidebarItem = InventoryManagerSidebarItem.jobBaseInventory;
    update();
    Get.toNamed(RoutesConstants.inventoryManagerJobBaseInventoryScreen);
  }

  void onOpenAddPurchaseOrder() {
    Get.toNamed(RoutesConstants.inventoryManagerAddPurchaseOrderScreen);
  }

  void onOpenPurchaseOrderDetails(InventoryManagerPurchaseOrderRecord order) {
    Get.toNamed(
      RoutesConstants.inventoryManagerPurchaseOrderDetailsScreen,
      arguments: order,
    );
  }

  String nextPurchaseOrderCode() {
    return 'PUR-${(orders.length + 1).toString().padLeft(5, '0')}';
  }

  List<String> availableVendorNames() {
    return vendors
        .map((VendorRecordModel item) => item.vendorName.trim())
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> availablePartNames() {
    return parts
        .map((PartRecordModel item) => item.partName.trim())
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  VendorRecordModel? findVendorByName(String name) {
    final String query = name.trim().toLowerCase();
    for (final VendorRecordModel item in vendors) {
      if (item.vendorName.trim().toLowerCase() == query) {
        return item;
      }
    }
    return null;
  }

  PartRecordModel? findPartByName(String name) {
    final String query = name.trim().toLowerCase();
    for (final PartRecordModel item in parts) {
      if (item.partName.trim().toLowerCase() == query) {
        return item;
      }
    }
    return null;
  }

  Future<void> savePurchaseOrder({
    required String purchaseDate,
    required String vendorName,
    required String mobileNumber,
    required String email,
    required String address,
    required String manufacturerName,
    required String partName,
    required String price,
    required String quantity,
  }) async {
    final int unitPrice =
        int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final int quantityValue =
        int.tryParse(quantity.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    await _inventoryService.savePurchaseOrder(
      PurchaseOrderRecordModel(
        documentId: '',
        code: nextPurchaseOrderCode(),
        purchaseDate: purchaseDate.trim(),
        vendorName: vendorName.trim(),
        mobileNumber: mobileNumber.trim(),
        email: email.trim(),
        address: address.trim(),
        manufacturerName: manufacturerName.trim(),
        partName: partName.trim(),
        price: unitPrice,
        quantity: quantityValue,
        amount: unitPrice * quantityValue,
        createdAt: null,
        updatedAt: null,
      ),
    );
  }
}

class InventoryManagerPurchaseOrderRecord {
  final String documentId;
  final String purchaseNumber;
  final String purchaseDate;
  final String vendorName;
  final String mobileNumber;
  final String email;
  final String address;
  final String manufacturerName;
  final String partName;
  final int price;
  final int quantity;
  final int amount;
  final String statusLabel;

  const InventoryManagerPurchaseOrderRecord({
    this.documentId = '',
    required this.purchaseNumber,
    required this.purchaseDate,
    required this.vendorName,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.manufacturerName,
    required this.partName,
    required this.price,
    required this.quantity,
    required this.amount,
    required this.statusLabel,
  });
}
