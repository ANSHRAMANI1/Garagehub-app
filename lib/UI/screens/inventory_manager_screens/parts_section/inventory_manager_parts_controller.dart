import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';

class InventoryManagerPartsController extends GetxController {
  String userName = 'Inventory Manager';
  String profileImageUrl = '';
  final InventoryService _inventoryService = InventoryService.to;
  StreamSubscription<List<PartRecordModel>>? _partsSubscription;
  StreamSubscription<List<VendorRecordModel>>? _vendorsSubscription;

  InventoryManagerSidebarItem selectedSidebarItem =
      InventoryManagerSidebarItem.parts;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearchVisible = false;

  final List<InventoryManagerPartRecord> parts =
      <InventoryManagerPartRecord>[];
  final List<String> vendorNames = <String>[];

  @override
  void onInit() {
    super.onInit();
    selectedSidebarItem = InventoryManagerSidebarItem.parts;
    _loadProfile();
    _listenParts();
    _listenVendors();
  }

  @override
  void onClose() {
    _partsSubscription?.cancel();
    _vendorsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  List<InventoryManagerPartRecord> get filteredParts {
    if (searchQuery.trim().isEmpty) {
      return parts;
    }
    final String query = searchQuery.trim().toLowerCase();
    return parts.where((InventoryManagerPartRecord part) {
      return part.title.toLowerCase().contains(query) ||
          part.partCode.toLowerCase().contains(query) ||
          part.category.toLowerCase().contains(query) ||
          part.vendor.toLowerCase().contains(query) ||
          part.statusLabel.toLowerCase().contains(query);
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

  void _listenParts() {
    _partsSubscription?.cancel();
    _partsSubscription = _inventoryService.watchParts().listen((
      List<PartRecordModel> records,
    ) {
      parts
        ..clear()
        ..addAll(records.map(_mapPartRecord));
      update();
    });
  }

  void _listenVendors() {
    _vendorsSubscription?.cancel();
    _vendorsSubscription = _inventoryService.watchVendors().listen((
      List<VendorRecordModel> records,
    ) {
      vendorNames
        ..clear()
        ..addAll(
          records
              .map((VendorRecordModel item) => item.vendorName.trim())
              .where((String value) => value.isNotEmpty),
        );
      update();
    });
  }

  InventoryManagerPartRecord _mapPartRecord(PartRecordModel record) {
    final String normalizedCategory = record.category.toLowerCase();
    final String icon = normalizedCategory.contains('suspension') ||
            normalizedCategory.contains('shock')
        ? 'spark'
        : 'oil';
    return InventoryManagerPartRecord(
      documentId: record.documentId,
      partCode: record.code,
      title: record.partName,
      units: record.stockQuantity,
      statusLabel: _stockStatus(record.stockQuantity),
      icon: icon,
      date: record.date,
      category: record.category,
      vendor: record.vendorName,
      price: '₹${record.price}',
      manufacturerName: record.manufacturerName,
      warranty: record.warranty,
      imageUrl: record.imageUrl,
    );
  }

  String _stockStatus(int quantity) {
    if (quantity <= 0) {
      return 'Out of stock';
    }
    if (quantity <= 12) {
      return 'Low stock';
    }
    return 'In stock';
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
  }

  void onOpenVendors() {
    selectedSidebarItem = InventoryManagerSidebarItem.vendor;
    update();
    Get.toNamed(RoutesConstants.inventoryManagerVendorsScreen);
  }

  void onOpenPurchaseOrders() {
    selectedSidebarItem = InventoryManagerSidebarItem.purchaseOrders;
    update();
    Get.toNamed(RoutesConstants.inventoryManagerPurchaseOrdersScreen);
  }

  void onOpenJobBaseInventory() {
    selectedSidebarItem = InventoryManagerSidebarItem.jobBaseInventory;
    update();
    Get.toNamed(RoutesConstants.inventoryManagerJobBaseInventoryScreen);
  }

  void onOpenAddPart() {
    Get.toNamed(RoutesConstants.inventoryManagerAddPartScreen);
  }

  void onOpenEditPart(InventoryManagerPartRecord part) {
    Get.toNamed(
      RoutesConstants.inventoryManagerAddPartScreen,
      arguments: <String, dynamic>{'part': part},
    );
  }

  void onOpenPartDetails(InventoryManagerPartRecord part) {
    Get.toNamed(
      RoutesConstants.inventoryManagerPartDetailsScreen,
      arguments: part,
    );
  }

  InventoryOverviewItem partCardItem(InventoryManagerPartRecord part) {
    return InventoryOverviewItem(
      title: part.title,
      units: part.units,
      statusLabel: part.statusLabel,
      icon: part.icon,
      imageUrl: part.imageUrl,
    );
  }

  Future<void> savePart({
    String documentId = '',
    String partCode = '',
    required String date,
    required String partName,
    required String category,
    required String vendorName,
    required String price,
    required String stockQuantity,
    required String manufacturerName,
    required String warranty,
    String existingImageUrl = '',
    File? imageFile,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final String nextCode = partCode.trim().isNotEmpty
        ? partCode.trim()
        : 'PC-${(parts.length + 1).toString().padLeft(3, '0')}';
    await _inventoryService.savePart(
      PartRecordModel(
        documentId: documentId.trim(),
        code: nextCode,
        date: date.trim(),
        partName: partName.trim(),
        category: category.trim(),
        vendorName: vendorName.trim(),
        stockQuantity:
            int.tryParse(stockQuantity.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
        price: int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
        manufacturerName: manufacturerName.trim(),
        warranty: warranty.trim(),
        imageUrl: existingImageUrl.trim(),
        createdAt: null,
        updatedAt: null,
      ),
      imageFile: imageFile,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
  }
}

class InventoryManagerPartRecord {
  final String documentId;
  final String partCode;
  final String title;
  final int units;
  final String statusLabel;
  final String icon;
  final String date;
  final String category;
  final String vendor;
  final String price;
  final String manufacturerName;
  final String warranty;
  final String imageUrl;

  const InventoryManagerPartRecord({
    this.documentId = '',
    required this.partCode,
    required this.title,
    required this.units,
    required this.statusLabel,
    required this.icon,
    required this.date,
    required this.category,
    required this.vendor,
    required this.price,
    required this.manufacturerName,
    required this.warranty,
    this.imageUrl = '',
  });
}
