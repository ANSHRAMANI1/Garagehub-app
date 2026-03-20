import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_models.dart';
import 'package:intl/intl.dart';

class CustomerVehicleCard {
  final JobCardCreationModel jobCard;
  final String jobId;
  final String status;
  final String vehicleNumber;
  final String vehicleModel;
  final String fuelType;
  final int currentStageIndex;

  CustomerVehicleCard({
    required this.jobCard,
    required this.jobId,
    required this.status,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.fuelType,
    required this.currentStageIndex,
  });
}

class SuggestedRepairCard {
  final String jobId;
  final String status;
  final String title;
  final String description;
  final bool isApprovalRequired;

  SuggestedRepairCard({
    required this.jobId,
    required this.status,
    required this.title,
    required this.description,
    required this.isApprovalRequired,
  });
}

class HomeCustomerController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final JobCardService _jobCardService = JobCardService();
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;

  String userName = '';
  String userEmail = '';
  bool isLoading = false;

  final List<CustomerVehicleCard> vehicles = <CustomerVehicleCard>[];
  final List<SuggestedRepairCard> suggestedRepairs = <SuggestedRepairCard>[];

  List<CustomerVehicleCard> filteredVehicles = <CustomerVehicleCard>[];
  List<SuggestedRepairCard> filteredRepairs = <SuggestedRepairCard>[];

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadSuggestedRepairsDemo();
    _listenJobCards();
    _applySearch();
  }

  void _loadUserData() {
    try {
      final user = AuthService.to.firebaseUser.value;
      if (user != null) {
        userName = user.displayName ?? user.email ?? 'User';
        userEmail = (user.email ?? '').trim();
      }
    } catch (e) {
      log('Error loading user data: $e');
    }
  }

  void _loadSuggestedRepairsDemo() {
    suggestedRepairs
      ..clear()
      ..addAll(
        <SuggestedRepairCard>[
          SuggestedRepairCard(
            jobId: 'JC-10231',
            status: AppConstants.waitingForApprovalText.tr,
            title: AppConstants.tireRotationBalancingTitle.tr,
            description: AppConstants.tireRotationBalancingDesc.tr,
            isApprovalRequired: true,
          ),
          SuggestedRepairCard(
            jobId: 'JC-10231',
            status: AppConstants.approvedStatusText.tr,
            title: AppConstants.tireRotationBalancingTitle.tr,
            description: AppConstants.tireRotationBalancingDesc.tr,
            isApprovalRequired: false,
          ),
        ],
      );
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription =
        _jobCardService.watchJobCards().listen((List<JobCardCreationModel> data) {
      vehicles
        ..clear()
        ..addAll(
          data.where(_isMatchingCustomer).map(_mapJobCardToVehicle),
        );
      _applySearch();
      update();
    });
  }

  bool _isMatchingCustomer(JobCardCreationModel model) {
    if (userEmail.trim().isEmpty) {
      return false;
    }
    return model.email.trim().toLowerCase() ==
        userEmail.trim().toLowerCase();
  }

  CustomerVehicleCard _mapJobCardToVehicle(JobCardCreationModel model) {
    final String jobId =
        model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id;
    final String vehicleModel =
        model.brandName.isNotEmpty ? model.brandName : model.vehicleMake;

    return CustomerVehicleCard(
      jobCard: model,
      jobId: jobId,
      status: _statusLabel(model.status),
      vehicleNumber: model.vehicleNumber,
      vehicleModel: vehicleModel,
      fuelType: model.fuelType,
      currentStageIndex: _stageIndexForStatus(model.status),
    );
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppConstants.completedStatusText.tr;
      case 'testing':
        return AppConstants.testingStatusText.tr;
      case 'pending':
      default:
        return AppConstants.pendingStatusText.tr;
    }
  }

  int _stageIndexForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 4;
      case 'testing':
        return 3;
      case 'pending':
      default:
        return 1;
    }
  }

  bool get hasNoData =>
      filteredVehicles.isEmpty && filteredRepairs.isEmpty && !isLoading;

  void onSearchChanged(String value) {
    _applySearch();
    update();
  }

  void _applySearch() {
    final String query = searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      filteredVehicles = List<CustomerVehicleCard>.from(vehicles);
      filteredRepairs = List<SuggestedRepairCard>.from(suggestedRepairs);
      return;
    }

    filteredVehicles = vehicles.where((CustomerVehicleCard card) {
      return card.jobId.toLowerCase().contains(query) ||
          card.vehicleNumber.toLowerCase().contains(query) ||
          card.vehicleModel.toLowerCase().contains(query) ||
          card.status.toLowerCase().contains(query);
    }).toList();

    filteredRepairs = suggestedRepairs.where((SuggestedRepairCard card) {
      return card.jobId.toLowerCase().contains(query) ||
          card.title.toLowerCase().contains(query) ||
          card.description.toLowerCase().contains(query) ||
          card.status.toLowerCase().contains(query);
    }).toList();
  }

  void onApproveRepairTap(SuggestedRepairCard card) {
    Get.snackbar('Approval', 'Approval request sent for ${card.jobId}.');
  }

  void onSeeAllVehicles() {
    Get.toNamed(RoutesConstants.vehicleServiceHistoryScreen);
  }

  void onSeeAllRepairs() {
    Get.toNamed(RoutesConstants.suggestedRepairsScreen);
  }

  JobCard buildJobCardFromVehicle(CustomerVehicleCard card) {
    return _buildJobCardFromModel(card.jobCard, card);
  }

  JobCard _buildJobCardFromModel(
    JobCardCreationModel model,
    CustomerVehicleCard card,
  ) {
    final String price = _formatCurrency(
      _parseAmount(model.laborCost) + _parseAmount(model.partsCost),
    );
    return JobCard(
      jobId: card.jobId,
      status: card.status,
      customerName: userName.isEmpty ? AppConstants.defaultUserNameText.tr : userName,
      vehicleNumber: card.vehicleNumber,
      price: price,
      date: model.createdAt == null
          ? AppConstants.noInformationYet.tr
          : DateFormat('dd MMM yyyy').format(model.createdAt!),
      imageUrl: model.workRequestedImageUrl,
      details: _buildJobCardDetails(
        model: model,
        card: card,
        totalCost: price,
      ),
    );
  }

  JobCardDetailsData _buildJobCardDetails({
    required JobCardCreationModel model,
    required CustomerVehicleCard card,
    required String totalCost,
  }) {
    return JobCardDetailsData(
      headingStatus: card.status,
      elapsedTime: '01 : 20 : 11',
      progressLabel: '1h',
      progressValue: 0.2,
      customerInfo: const <DetailInfoRow>[
        DetailInfoRow(label: 'Garage name', value: 'Shree Auto garage'),
        DetailInfoRow(label: 'Contact Number', value: '9999977891'),
        DetailInfoRow(label: 'Address', value: '123, katargam, surat'),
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
        DetailInfoRow(label: 'Vehicle no.', value: card.vehicleNumber),
        DetailInfoRow(
          label: 'Fuel type',
          value: _valueOrFallback(card.fuelType),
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
        imageCount: model.workRequestedImageUrl.isNotEmpty ? 1 : 0,
        imageUrls: model.workRequestedImageUrl.isNotEmpty
            ? <String>[model.workRequestedImageUrl]
            : const <String>[],
      ),
      notes: const <JobCardNote>[],
      timeline: _buildTimelineItems(card.currentStageIndex),
      partsInfo: <DetailInfoRow>[
        DetailInfoRow(label: 'Part code', value: _valueOrFallback(model.partCode)),
        DetailInfoRow(label: 'Part name', value: _valueOrFallback(model.partName)),
        DetailInfoRow(
          label: 'Quantity Required',
          value: _valueOrFallback(model.quantityRequired),
        ),
        DetailInfoRow(label: 'Price', value: _formatCurrency(_parseAmount(model.partPrice))),
      ],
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
        CostInfoRow(label: 'Total', value: totalCost, isHighlighted: true),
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
    return '${AppConstants.currencySymbol.tr}$amount';
  }

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  List<JobCardTimelineItem> _buildTimelineItems(int currentStageIndex) {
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
        description: 'Customer called and approved \$674.10 estimate.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Work In Progress',
        description: 'Old components removed; new parts installation began.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Completed',
        description: 'Test drive complete; all systems green.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Ready for Pickup',
        description: 'Vehicle cleaned and parked in pickup area.',
        timestamp: '2025-12-09 / 09:30',
      ),
    ];

    final int safeIndex = currentStageIndex.clamp(0, baseItems.length - 1);
    return List<JobCardTimelineItem>.generate(baseItems.length, (int index) {
      final JobCardTimelineItem item = baseItems[index];
      return JobCardTimelineItem(
        title: item.title,
        description: item.description,
        timestamp: item.timestamp,
        isCompleted: index <= safeIndex,
      );
    });
  }

  @override
  void onClose() {
    _jobCardSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

}
