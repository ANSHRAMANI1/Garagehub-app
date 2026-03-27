import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/customer_home_models.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:intl/intl.dart';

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

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription =
        _jobCardService.watchJobCards().listen((List<JobCardCreationModel> data) {
      final Iterable<JobCardCreationModel> customerJobs = data.where(
        (JobCardCreationModel model) => _isMatchingCustomer(model),
      );

      vehicles
        ..clear()
        ..addAll(
          customerJobs
              .where(_isVisibleOnVehicleSection)
              .map(_mapJobCardToVehicle),
        );

      suggestedRepairs
        ..clear()
        ..addAll(
          customerJobs
              .where(_isSuggestedRepairJob)
              .map(_mapJobCardToSuggestedRepair),
        );

      _applySearch();
      update();
    });
  }

  bool _isMatchingCustomer(JobCardCreationModel model) {
    if (userEmail.trim().isEmpty) {
      return false;
    }
    return model.email.trim().toLowerCase() == userEmail.trim().toLowerCase();
  }

  bool _isVisibleOnVehicleSection(JobCardCreationModel model) {
    return model.statusEnum != JobCardStatus.completed;
  }

  bool _isSuggestedRepairJob(JobCardCreationModel model) {
    if (model.recommendedService.trim().isEmpty) {
      return false;
    }
    return model.statusEnum == JobCardStatus.sentForApproval ||
        model.statusEnum == JobCardStatus.estimateApproved ||
        model.statusEnum == JobCardStatus.estimationDeclined;
  }

  CustomerVehicleCard _mapJobCardToVehicle(JobCardCreationModel model) {
    final String jobId =
        model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id;
    final String vehicleModel =
        model.brandName.isNotEmpty ? model.brandName : model.vehicleMake;

    return CustomerVehicleCard(
      jobCard: model,
      jobId: jobId,
      status: model.statusEnum.label,
      vehicleNumber: model.vehicleNumber,
      vehicleModel: vehicleModel,
      fuelType: model.fuelType,
      currentStageIndex: model.statusEnum.timelineStageIndex,
    );
  }

  SuggestedRepairCard _mapJobCardToSuggestedRepair(JobCardCreationModel model) {
    final String jobId =
        model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id;
    return SuggestedRepairCard(
      jobCard: model,
      jobId: jobId,
      status: model.statusEnum.label,
      title: _valueOrFallback(model.recommendedService),
      description: _valueOrFallback(model.recommendationReason),
      isApprovalRequired: model.statusEnum == JobCardStatus.sentForApproval,
    );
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

  void openSuggestedRepair(SuggestedRepairCard card) {
    final JobCard jobCard = buildJobCardFromSuggestedRepair(card);
    Get.toNamed(
      RoutesConstants.jobCardDetailsScreen,
      arguments: <String, dynamic>{
        'jobCard': jobCard,
        'isCustomerView': true,
      },
    );
  }

  void onApproveRepairTap(SuggestedRepairCard card) {
    openSuggestedRepair(card);
  }

  void onSeeAllVehicles() {
    Get.toNamed(RoutesConstants.vehicleServiceHistoryScreen);
  }

  void onSeeAllRepairs() {
    Get.toNamed(RoutesConstants.suggestedRepairsScreen);
  }

  Future<void> refreshData() async {
    try {
      _loadUserData();
      _listenJobCards();
      _applySearch();
      update();
      await Future<void>.delayed(const Duration(milliseconds: 350));
    } catch (e) {
      log('Error refreshing customer home data: $e');
    }
  }

  JobCard buildJobCardFromVehicle(CustomerVehicleCard card) {
    return _buildJobCardFromModel(
      card.jobCard,
      jobId: card.jobId,
      useSuggestedRepairDetails: false,
    );
  }

  JobCard buildJobCardFromSuggestedRepair(SuggestedRepairCard card) {
    return _buildJobCardFromModel(
      card.jobCard,
      jobId: card.jobId,
      useSuggestedRepairDetails: true,
    );
  }

  JobCard _buildJobCardFromModel(
    JobCardCreationModel model, {
    required String jobId,
    required bool useSuggestedRepairDetails,
  }) {
    final String price = _formatCurrency(
      _parseAmount(model.laborCost) + _parseAmount(model.partsCost),
    );
    return JobCard(
      recordId: model.id,
      jobId: jobId,
      status: model.statusEnum,
      customerName:
          userName.isEmpty ? AppConstants.defaultUserNameText.tr : userName,
      vehicleNumber: model.vehicleNumber,
      price: price,
      date: model.createdAt == null
          ? AppConstants.noInformationYet.tr
          : DateFormat('dd MMM yyyy').format(model.createdAt!),
      imageUrl: model.workRequestedImageUrl,
      diagnosisDurationSeconds: model.diagnosisDurationSeconds,
      repairDurationSeconds: model.repairDurationSeconds,
      activeTimerType: model.activeTimerType,
      activeTimerStartedAt: model.activeTimerStartedAt,
      declineReasons: model.declineReasons,
      details: _buildJobCardDetails(
        model: model,
        totalCost: price,
        useSuggestedRepairDetails: useSuggestedRepairDetails,
      ),
    );
  }

  JobCardDetailsData _buildJobCardDetails({
    required JobCardCreationModel model,
    required String totalCost,
    required bool useSuggestedRepairDetails,
  }) {
    return JobCardDetailsData(
      headingStatus: model.statusEnum.label,
      elapsedTime: '01 : 20 : 11',
      progressLabel: model.statusEnum.progressLabel,
      progressValue: model.statusEnum.progressValue,
      suggestedRepairReason: _valueOrFallback(model.recommendationReason),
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
        serviceName: _valueOrFallback(
          useSuggestedRepairDetails
              ? model.recommendedService
              : model.serviceType,
        ),
        complaint: _valueOrFallback(
          useSuggestedRepairDetails
              ? model.recommendationReason
              : model.customerComplaint,
        ),
        imageCount: model.resolvedWorkRequestedImageUrls.length,
        imageUrls: model.resolvedWorkRequestedImageUrls,
      ),
      notes: model.notes,
      timeline: _buildTimelineItems(model.statusEnum.timelineStageIndex),
      partsInfo: <DetailInfoRow>[
        DetailInfoRow(label: 'Part code', value: _valueOrFallback(model.partCode)),
        DetailInfoRow(label: 'Part name', value: _valueOrFallback(model.partName)),
        DetailInfoRow(
          label: 'Quantity Required',
          value: _valueOrFallback(model.quantityRequired),
        ),
        DetailInfoRow(
          label: 'Price',
          value: _formatCurrency(_parseAmount(model.partPrice)),
        ),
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
