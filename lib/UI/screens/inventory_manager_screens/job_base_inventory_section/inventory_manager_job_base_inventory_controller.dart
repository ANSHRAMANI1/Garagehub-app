import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/inventory_record_models.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/inventory_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';

class InventoryManagerJobBaseInventoryController extends GetxController {
  final JobCardService _jobCardService = JobCardService();
  final InventoryService _inventoryService = InventoryService.to;
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;
  StreamSubscription<List<PartRecordModel>>? _partsSubscription;
  List<JobCardCreationModel> _jobCardRecords = <JobCardCreationModel>[];
  List<PartRecordModel> _partRecords = <PartRecordModel>[];

  String userName = 'Inventory Manager';
  String profileImageUrl = '';
  InventoryManagerSidebarItem selectedSidebarItem =
      InventoryManagerSidebarItem.jobBaseInventory;
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearchVisible = false;
  final List<JobBasedInventoryItem> requestedJobCards =
      <JobBasedInventoryItem>[];

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
    _listenJobCards();
    _listenParts();
  }

  @override
  void onClose() {
    _jobCardSubscription?.cancel();
    _partsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  List<JobBasedInventoryItem> get filteredRequestedJobCards {
    if (searchQuery.trim().isEmpty) {
      return requestedJobCards;
    }
    final String query = searchQuery.trim().toLowerCase();
    return requestedJobCards.where((JobBasedInventoryItem item) {
      return item.jobCardNumber.toLowerCase().contains(query) ||
          item.partNumber.toLowerCase().contains(query) ||
          item.partName.toLowerCase().contains(query) ||
          item.priorityLabel.toLowerCase().contains(query);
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

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription = _jobCardService.watchJobCards().listen((
      List<JobCardCreationModel> records,
    ) {
      _jobCardRecords = records;
      _refreshRequestedJobCards();
      update();
    });
  }

  void _listenParts() {
    _partsSubscription?.cancel();
    _partsSubscription = _inventoryService.watchParts().listen((
      List<PartRecordModel> records,
    ) {
      _partRecords = records;
      _refreshRequestedJobCards();
      update();
    });
  }

  void _refreshRequestedJobCards() {
    requestedJobCards
      ..clear()
      ..addAll(
        _jobCardRecords
            .where(
              (JobCardCreationModel item) =>
                  item.partRequestStatusEnum != JobCardPartRequestStatus.none,
            )
            .map(_mapJobCardItem),
      );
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
      suggestedRepairReason: _valueOrFallback(model.recommendationReason),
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
      timeline: _buildTimelineItems(status),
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

  List<JobCardTimelineItem> _buildTimelineItems(JobCardStatus status) {
    const List<JobCardTimelineItem> baseItems = <JobCardTimelineItem>[
      JobCardTimelineItem(
        title: 'Job Card Created',
        description: 'Customer drop-off and initial write-up.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Diagnosis Started',
        description: 'Vehicle moved to Bay 3.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Estimate Approved',
        description: 'Customer called and approved estimate.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Work In Progress',
        description: 'Parts replacement and repair work started.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Quality Check',
        description: 'Vehicle inspection completed.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Ready for Pickup',
        description: 'Job is ready for delivery.',
        timestamp: '2025-12-09 / 09:30',
      ),
    ];

    final int currentIndex = status.timelineStageIndex;
    return List<JobCardTimelineItem>.generate(baseItems.length, (int index) {
      final JobCardTimelineItem item = baseItems[index];
      return JobCardTimelineItem(
        title: item.title,
        description: item.description,
        timestamp: item.timestamp,
        isCompleted: index <= currentIndex,
      );
    });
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

  void onOpenHome() {
    selectedSidebarItem = InventoryManagerSidebarItem.home;
    update();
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
    Get.toNamed(RoutesConstants.inventoryManagerPurchaseOrdersScreen);
  }

  void onOpenJobBaseInventory() {
    selectedSidebarItem = InventoryManagerSidebarItem.jobBaseInventory;
    update();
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
