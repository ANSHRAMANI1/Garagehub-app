import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';

class InventoryManagerHomeController extends GetxController {
  String userName = 'Inventory Manager';
  String profileImageUrl = '';
  final JobCardService _jobCardService = JobCardService();
  final InventoryService _inventoryService = InventoryService.to;
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;
  StreamSubscription<List<PartRecordModel>>? _partsSubscription;
  StreamSubscription<List<VendorRecordModel>>? _vendorsSubscription;
  List<JobCardCreationModel> _jobCardRecords = <JobCardCreationModel>[];
  List<PartRecordModel> _partRecords = <PartRecordModel>[];
  InventoryManagerSidebarItem selectedSidebarItem =
      InventoryManagerSidebarItem.home;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearchVisible = false;

  final List<InventoryOverviewItem> inventoryAlerts = <InventoryOverviewItem>[];

  final List<JobBasedInventoryItem> jobBasedInventory =
      <JobBasedInventoryItem>[];

  final List<VendorItem> vendors = <VendorItem>[];

  int get outOfStockCount => inventoryAlerts
      .where((InventoryOverviewItem item) => item.units == 0)
      .length;

  List<InventoryOverviewItem> get filteredInventoryAlerts {
    if (searchQuery.trim().isEmpty) {
      return inventoryAlerts;
    }
    final String query = searchQuery.trim().toLowerCase();
    return inventoryAlerts.where((InventoryOverviewItem item) {
      return item.title.toLowerCase().contains(query) ||
          item.statusLabel.toLowerCase().contains(query);
    }).toList();
  }

  List<JobBasedInventoryItem> get filteredJobBasedInventory {
    if (searchQuery.trim().isEmpty) {
      return jobBasedInventory;
    }
    final String query = searchQuery.trim().toLowerCase();
    return jobBasedInventory.where((JobBasedInventoryItem item) {
      return item.jobCardNumber.toLowerCase().contains(query) ||
          item.partNumber.toLowerCase().contains(query) ||
          item.partName.toLowerCase().contains(query) ||
          item.priorityLabel.toLowerCase().contains(query);
    }).toList();
  }

  List<VendorItem> get filteredVendors {
    if (searchQuery.trim().isEmpty) {
      return vendors;
    }
    final String query = searchQuery.trim().toLowerCase();
    return vendors.where((VendorItem item) {
      return item.vendorName.toLowerCase().contains(query) ||
          item.brandLabel.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          item.statusLabel.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    selectedSidebarItem = InventoryManagerSidebarItem.home;
    _loadProfile();
    _listenJobCards();
    _listenParts();
    _listenVendors();
  }

  @override
  void onClose() {
    _jobCardSubscription?.cancel();
    _partsSubscription?.cancel();
    _vendorsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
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

  Future<void> _loadProfile() async {
    try {
      final UserProfileData profile = await ProfileService.to.getProfile();
      if (profile.name.trim().isNotEmpty) {
        userName = profile.name.trim();
      }
      profileImageUrl = profile.photoUrl.trim();
    } catch (_) {
      // Keep fallback placeholders if profile loading fails.
    }
    update();
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription = _jobCardService.watchJobCards().listen((
      List<JobCardCreationModel> records,
    ) {
      _jobCardRecords = records;
      _refreshJobBasedInventory();
      update();
    });
  }

  void _listenParts() {
    _partsSubscription?.cancel();
    _partsSubscription = _inventoryService.watchParts().listen((
      List<PartRecordModel> records,
    ) {
      final List<PartRecordModel> sorted = List<PartRecordModel>.from(records)
        ..sort((PartRecordModel a, PartRecordModel b) {
          final int quantityCompare = a.stockQuantity.compareTo(
            b.stockQuantity,
          );
          if (quantityCompare != 0) {
            return quantityCompare;
          }
          return a.partName.toLowerCase().compareTo(b.partName.toLowerCase());
        });
      _partRecords = records;
      inventoryAlerts
        ..clear()
        ..addAll(sorted.take(5).map(_mapInventoryAlert));
      _refreshJobBasedInventory();
      update();
    });
  }

  void _refreshJobBasedInventory() {
    jobBasedInventory
      ..clear()
      ..addAll(
        _jobCardRecords
            .where(
              (JobCardCreationModel item) =>
                  item.partRequestStatusEnum != JobCardPartRequestStatus.none,
            )
            .take(5)
            .map(_mapJobCardItem),
      );
  }

  void _listenVendors() {
    _vendorsSubscription?.cancel();
    _vendorsSubscription = _inventoryService.watchVendors().listen((
      List<VendorRecordModel> records,
    ) {
      vendors
        ..clear()
        ..addAll(records.take(5).map(_mapVendorItem));
      update();
    });
  }

  InventoryOverviewItem _mapInventoryAlert(PartRecordModel record) {
    final String normalizedCategory = record.category.toLowerCase();
    final String icon =
        normalizedCategory.contains('suspension') ||
            normalizedCategory.contains('shock')
        ? 'spark'
        : 'oil';
    return InventoryOverviewItem(
      title: record.partName,
      units: record.stockQuantity,
      statusLabel: _stockStatus(record.stockQuantity),
      icon: icon,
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

  VendorItem _mapVendorItem(VendorRecordModel record) {
    final String brandLabel = _vendorBrandLabel(record.vendorName);
    final String category = record.categories.isNotEmpty
        ? record.categories.first
        : 'General';
    final String status = record.gender.trim().toLowerCase() == 'female'
        ? 'Inactive'
        : 'Available';
    return VendorItem(
      brandLabel: brandLabel,
      vendorName: record.vendorName,
      category: category,
      statusLabel: status,
      imageUrl: record.logoUrl,
    );
  }

  String _vendorBrandLabel(String vendorName) {
    final List<String> parts = vendorName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String value) => value.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'Vendor';
    }
    return parts.first;
  }

  JobBasedInventoryItem _mapJobCardItem(JobCardCreationModel model) {
    final PartRecordModel? matchedPart = _matchInventoryPart(model);
    return JobBasedInventoryItem(
      jobCard: _mapJobCardFromModel(model),
      jobCardNumber: model.jobCardNumber.isNotEmpty
          ? model.jobCardNumber
          : model.id,
      partNumber: model.partCode.trim().isEmpty
          ? AppConstants.noInformationYet.tr
          : model.partCode.trim(),
      partName: model.partName.trim().isEmpty
          ? AppConstants.noInformationYet.tr
          : model.partName.trim(),
      quantity: int.tryParse(model.quantityRequired.trim()) ?? 0,
      priorityLabel: _jobInventoryPriorityLabel(model, matchedPart),
    );
  }

  JobCard _mapJobCardFromModel(JobCardCreationModel model) {
    final String jobId = model.jobCardNumber.isNotEmpty
        ? model.jobCardNumber
        : model.id;
    final int totalAmount =
        _parseAmount(model.laborCost) + _parseAmount(model.partsCost);
    final String price = _formatCurrency(totalAmount);
    final String date = model.createdAt == null
        ? AppConstants.noInformationYet.tr
        : _dateFormatter.format(model.createdAt!);
    final JobCardStatus status = model.statusEnum;

    return JobCard(
      recordId: model.id,
      jobId: jobId,
      status: status,
      customerName: model.customerName,
      vehicleNumber: model.vehicleNumber,
      price: price,
      date: date,
      imageUrl: model.workRequestedImageUrl,
      diagnosisDurationSeconds: model.diagnosisDurationSeconds,
      repairDurationSeconds: model.repairDurationSeconds,
      activeTimerType: model.activeTimerType,
      activeTimerStartedAt: model.activeTimerStartedAt,
      declineReasons: model.declineReasons,
      details: _buildJobCardDetailsFromModel(model, price),
      partRequestStatus: model.partRequestStatusEnum,
      inventoryPartId: model.inventoryPartId,
      issuedQuantity: model.issuedQuantity,
      stockAvailableBeforeIssue: model.stockAvailableBeforeIssue,
      stockAvailableAfterIssue: model.stockAvailableAfterIssue,
      partRequestedAt: model.partRequestedAt,
      partApprovedAt: model.partApprovedAt,
    );
  }

  JobCardDetailsData _buildJobCardDetailsFromModel(
    JobCardCreationModel model,
    String total,
  ) {
    final JobCardStatus status = model.statusEnum;
    return JobCardDetailsData(
      headingStatus: status.label,
      elapsedTime: '01 : 20 : 11',
      progressLabel: status.progressLabel,
      progressValue: status.progressValue,
      suggestedRepairReason: model.recommendationReason.trim(),
      customerInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: 'Customer name',
          value: _valueOrFallback(model.customerName),
        ),
        DetailInfoRow(label: 'Email', value: _valueOrFallback(model.email)),
        DetailInfoRow(
          label: 'Mobile no.',
          value: _valueOrFallback(model.mobileNumber),
        ),
        DetailInfoRow(label: 'Address', value: _valueOrFallback(model.address)),
      ],
      vehicleInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: 'Brand name',
          value: _valueOrFallback(model.brandName),
        ),
        DetailInfoRow(
          label: 'Vehicle type',
          value: _valueOrFallback(model.vehicleType),
        ),
        DetailInfoRow(
          label: 'Vehicle no.',
          value: _valueOrFallback(model.vehicleNumber),
        ),
        DetailInfoRow(
          label: 'Fuel type',
          value: _valueOrFallback(model.fuelType),
        ),
        DetailInfoRow(
          label: 'Vehicle make',
          value: _valueOrFallback(model.vehicleMake),
        ),
        DetailInfoRow(
          label: 'Year of Manufacture',
          value: _valueOrFallback(model.yearOfManufacture),
        ),
      ],
      workDetails: WorkRequestedDetails(
        serviceType: _valueOrFallback(model.serviceType),
        serviceName: _valueOrFallback(model.recommendedService),
        complaint: _valueOrFallback(model.customerComplaint),
        imageCount: model.resolvedWorkRequestedImageUrls.length,
        imageUrls: model.resolvedWorkRequestedImageUrls,
      ),
      notes: model.notes,
      timeline: const <JobCardTimelineItem>[],
      partsInfo: _buildPartsInfoRows(model),
      estimatedCost: <CostInfoRow>[
        CostInfoRow(
          label: 'Labor cost',
          value: _formatCurrency(_parseAmount(model.laborCost)),
        ),
        CostInfoRow(
          label: 'Parts Cost',
          value: _formatCurrency(_parseAmount(model.partsCost)),
        ),
        const CostInfoRow(label: 'GST', value: '18 %'),
        CostInfoRow(label: 'Total', value: total, isHighlighted: true),
      ],
    );
  }

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  String _formatCurrency(int amount) {
    if (amount == 0) {
      return AppConstants.noInformationYet.tr;
    }
    return '${AppConstants.currencySymbol.tr}${_currencyFormatter.format(amount)}';
  }

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  List<DetailInfoRow> _buildPartsInfoRows(JobCardCreationModel model) {
    final List<DetailInfoRow> rows = <DetailInfoRow>[
      DetailInfoRow(
        label: 'Part code',
        value: _valueOrFallback(model.partCode),
      ),
      DetailInfoRow(
        label: 'Part name',
        value: _valueOrFallback(model.partName),
      ),
      DetailInfoRow(
        label: 'Quantity Required',
        value: _valueOrFallback(model.quantityRequired),
      ),
      DetailInfoRow(
        label: 'Price',
        value: _formatCurrency(_parseAmount(model.partPrice)),
      ),
      DetailInfoRow(
        label: 'Part request status',
        value: model.partRequestStatusEnum.label,
      ),
    ];

    if (model.partRequestStatusEnum == JobCardPartRequestStatus.approved) {
      rows.addAll(<DetailInfoRow>[
        DetailInfoRow(
          label: 'Issued quantity',
          value:
              '${model.issuedQuantity} unit${model.issuedQuantity == 1 ? '' : 's'}',
        ),
        DetailInfoRow(
          label: 'Stock before issue',
          value: '${model.stockAvailableBeforeIssue} units',
        ),
        DetailInfoRow(
          label: 'Stock after issue',
          value: '${model.stockAvailableAfterIssue} units',
        ),
      ]);
    }
    return rows;
  }

  PartRecordModel? _matchInventoryPart(JobCardCreationModel model) {
    final String partCode = model.partCode.trim().toLowerCase();
    final String partName = model.partName.trim().toLowerCase();
    for (final PartRecordModel record in _partRecords) {
      if (partCode.isNotEmpty && record.code.trim().toLowerCase() == partCode) {
        return record;
      }
      if (partName.isNotEmpty &&
          record.partName.trim().toLowerCase() == partName) {
        return record;
      }
    }
    return null;
  }

  String _jobInventoryPriorityLabel(
    JobCardCreationModel model,
    PartRecordModel? matchedPart,
  ) {
    if (model.partRequestStatusEnum == JobCardPartRequestStatus.approved) {
      return 'Issued';
    }

    final int quantityRequired =
        int.tryParse(model.quantityRequired.trim()) ?? 0;
    if (matchedPart == null) {
      return 'Part missing';
    }
    if (matchedPart.stockQuantity <= 0) {
      return 'Out of stock';
    }
    if (matchedPart.stockQuantity < quantityRequired) {
      return 'Short stock';
    }
    if (matchedPart.stockQuantity <= quantityRequired + 2) {
      return 'Low stock';
    }
    return 'Ready';
  }

  void onOpenProfile() {
    Get.toNamed(RoutesConstants.profileScreen);
  }

  void onOpenNotifications() {
    Get.toNamed(RoutesConstants.notificationsScreen);
  }

  void onSidebarItemTap(InventoryManagerSidebarItem item) {
    selectedSidebarItem = item;
    update();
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
    Get.toNamed(RoutesConstants.inventoryManagerPurchaseOrdersScreen);
  }

  void onOpenJobBaseInventory() {
    Get.toNamed(RoutesConstants.inventoryManagerJobBaseInventoryScreen);
  }

  void onOpenJobCardDetails(JobBasedInventoryItem item) {
    Get.toNamed(
      RoutesConstants.jobCardDetailsScreen,
      arguments: <String, dynamic>{
        'jobCard': item.jobCard,
        'viewMode': 'inventoryManager',
      },
    );
  }
}

enum InventoryManagerSidebarItem {
  home,
  parts,
  vendor,
  purchaseOrders,
  jobBaseInventory,
  profile,
}

class InventoryOverviewItem {
  final String title;
  final int units;
  final String statusLabel;
  final String icon;
  final String imageUrl;

  const InventoryOverviewItem({
    required this.title,
    required this.units,
    required this.statusLabel,
    required this.icon,
    this.imageUrl = '',
  });
}

class JobBasedInventoryItem {
  final JobCard jobCard;
  final String jobCardNumber;
  final String partNumber;
  final String partName;
  final int quantity;
  final String priorityLabel;

  const JobBasedInventoryItem({
    required this.jobCard,
    required this.jobCardNumber,
    required this.partNumber,
    required this.partName,
    required this.quantity,
    required this.priorityLabel,
  });
}

class VendorItem {
  final String brandLabel;
  final String vendorName;
  final String category;
  final String statusLabel;
  final String imageUrl;

  const VendorItem({
    required this.brandLabel,
    required this.vendorName,
    required this.category,
    required this.statusLabel,
    this.imageUrl = '',
  });
}
