import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';

class InventoryManagerVendorsController extends GetxController {
  String userName = 'Inventory Manager';
  String profileImageUrl = '';
  final InventoryService _inventoryService = InventoryService.to;
  StreamSubscription<List<VendorRecordModel>>? _vendorsSubscription;

  InventoryManagerSidebarItem selectedSidebarItem =
      InventoryManagerSidebarItem.vendor;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearchVisible = false;

  final List<InventoryManagerVendorRecord> vendors =
      <InventoryManagerVendorRecord>[];

  @override
  void onInit() {
    super.onInit();
    selectedSidebarItem = InventoryManagerSidebarItem.vendor;
    _loadProfile();
    _listenVendors();
  }

  @override
  void onClose() {
    _vendorsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  List<InventoryManagerVendorRecord> get filteredVendors {
    if (searchQuery.trim().isEmpty) {
      return vendors;
    }
    final String query = searchQuery.trim().toLowerCase();
    return vendors.where((InventoryManagerVendorRecord vendor) {
      return vendor.vendorId.toLowerCase().contains(query) ||
          vendor.vendorName.toLowerCase().contains(query) ||
          vendor.contactPersonName.toLowerCase().contains(query) ||
          vendor.email.toLowerCase().contains(query) ||
          vendor.statusLabel.toLowerCase().contains(query) ||
          vendor.categories.any(
            (String category) => category.toLowerCase().contains(query),
          );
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

  void _listenVendors() {
    _vendorsSubscription?.cancel();
    _vendorsSubscription = _inventoryService.watchVendors().listen((
      List<VendorRecordModel> records,
    ) {
      vendors
        ..clear()
        ..addAll(records.map(_mapVendorRecord));
      update();
    });
  }

  InventoryManagerVendorRecord _mapVendorRecord(VendorRecordModel record) {
    final String status = record.gender.toLowerCase() == 'female'
        ? 'Inactive'
        : 'Available';
    return InventoryManagerVendorRecord(
      documentId: record.documentId,
      vendorId: record.code,
      contactPersonName: record.contactPersonName,
      vendorName: record.vendorName,
      mobileNumber: record.mobileNumber,
      email: record.email,
      address: record.address,
      categories: record.categories,
      gender: record.gender,
      logoUrl: record.logoUrl,
      statusLabel: status,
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

  void onOpenAddVendor() {
    Get.toNamed(RoutesConstants.inventoryManagerAddVendorScreen);
  }

  void onOpenVendorDetails(InventoryManagerVendorRecord vendor) {
    Get.toNamed(
      RoutesConstants.inventoryManagerVendorDetailsScreen,
      arguments: vendor,
    );
  }

  Future<void> saveVendor({
    required String contactPersonName,
    required String vendorName,
    required String mobileNumber,
    required String email,
    required String address,
    required List<String> categories,
    required String gender,
    File? logoFile,
    Uint8List? logoBytes,
    String? logoFileName,
  }) async {
    final String nextCode = 'V${(vendors.length + 1).toString().padLeft(3, '0')}';
    await _inventoryService.saveVendor(
      VendorRecordModel(
        documentId: '',
        code: nextCode,
        contactPersonName: contactPersonName.trim(),
        vendorName: vendorName.trim(),
        mobileNumber: mobileNumber.trim(),
        email: email.trim(),
        address: address.trim(),
        categories: categories,
        gender: gender.trim(),
        logoUrl: '',
        createdAt: null,
        updatedAt: null,
      ),
      logoFile: logoFile,
      logoBytes: logoBytes,
      logoFileName: logoFileName,
    );
  }
}

class InventoryManagerVendorRecord {
  final String documentId;
  final String vendorId;
  final String contactPersonName;
  final String vendorName;
  final String mobileNumber;
  final String email;
  final String address;
  final List<String> categories;
  final String gender;
  final String logoUrl;
  final String statusLabel;

  const InventoryManagerVendorRecord({
    this.documentId = '',
    required this.vendorId,
    required this.contactPersonName,
    required this.vendorName,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.categories,
    required this.gender,
    required this.logoUrl,
    required this.statusLabel,
  });
}
