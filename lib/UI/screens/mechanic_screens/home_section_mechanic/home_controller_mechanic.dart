import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class HomeController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final JobCardService _jobCardService = JobCardService();
  final NumberFormat _currencyFormatter = NumberFormat.decimalPattern();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;

  // ── State ──
  String userName = '';
  String userEmail = '';
  int totalItems = 0;
  int activeItems = 0;
  bool isLoading = false;
  bool isUploadImageMode = false;
  final List<String> recentActivities = <String>[];

  // ── Job Cards State ──
  List<JobCard> jobCards = <JobCard>[];
  List<JobCard> filteredJobCards = <JobCard>[];
  String selectedFilter = 'All';
  bool showFilterDropdown = false;

  static const List<String> uploadImageFilters = <String>[
    AppConstants.uploadImageFilterAll,
    AppConstants.uploadImageFilterToday,
    AppConstants.uploadImageFilterPending,
    AppConstants.uploadImageFilterOnWorking,
    AppConstants.uploadImageFilterCompleted,
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadStats();
    _loadRecentActivity();
    _listenJobCards();
  }

  /// Load user data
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

  /// Load user stats
  void _loadStats() {
    // TODO: Implement actual stats loading from your data source
    totalItems = 0;
    activeItems = 0;
  }

  /// Load recent activities
  void _loadRecentActivity() {
    // TODO: Implement actual activity loading from your data source
    recentActivities.clear();
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription = _jobCardService.watchJobCards().listen((
      List<JobCardCreationModel> data,
    ) {
      jobCards = data
          .where(_isAssignedToMechanic)
          .map(_mapJobCardFromModel)
          .toList();
      _filterJobCards();
      update();
    });
  }

  bool _isAssignedToMechanic(JobCardCreationModel model) {
    if (userEmail.trim().isEmpty) {
      return false;
    }
    return model.employeeId.trim().toLowerCase() ==
        userEmail.trim().toLowerCase();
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
      elapsedTime: _formatDuration(
        Duration(seconds: model.diagnosisDurationSeconds),
      ),
      progressLabel: status.progressLabel,
      progressValue: status.progressValue,
      suggestedRepairReason: _valueOrFallback(model.recommendationReason),
      customerInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: AppConstants.customerNameText,
          value: _valueOrFallback(model.customerName),
        ),
        DetailInfoRow(
          label: AppConstants.emailText,
          value: _valueOrFallback(model.email),
        ),
        DetailInfoRow(
          label: AppConstants.mobileNumberText,
          value: _valueOrFallback(model.mobileNumber),
        ),
        DetailInfoRow(
          label: AppConstants.addressText,
          value: _valueOrFallback(model.address),
        ),
      ],
      vehicleInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: AppConstants.brandNameText,
          value: _valueOrFallback(model.brandName),
        ),
        DetailInfoRow(
          label: AppConstants.vehicleTypeText,
          value: _valueOrFallback(model.vehicleType),
        ),
        DetailInfoRow(
          label: AppConstants.vehicleNumberText,
          value: _valueOrFallback(model.vehicleNumber),
        ),
        DetailInfoRow(
          label: AppConstants.fuelTypeText,
          value: _valueOrFallback(model.fuelType),
        ),
        DetailInfoRow(
          label: AppConstants.vehicleMakeText,
          value: _valueOrFallback(model.vehicleMake),
        ),
        DetailInfoRow(
          label: AppConstants.yearOfManufactureText,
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
          label: AppConstants.laborCostText,
          value: _formatCurrency(_parseAmount(model.laborCost)),
        ),
        CostInfoRow(
          label: AppConstants.partsCostText,
          value: _formatCurrency(_parseAmount(model.partsCost)),
        ),
        const CostInfoRow(
          label: AppConstants.gstText,
          value: AppConstants.gstValueText,
        ),
        CostInfoRow(
          label: AppConstants.totalText,
          value: total,
          isHighlighted: true,
        ),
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

  String _formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')} : '
        '${minutes.toString().padLeft(2, '0')} : '
        '${seconds.toString().padLeft(2, '0')}';
  }

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  List<DetailInfoRow> _buildPartsInfoRows(JobCardCreationModel model) {
    final List<DetailInfoRow> rows = <DetailInfoRow>[
      DetailInfoRow(
        label: AppConstants.partCodeText,
        value: _valueOrFallback(model.partCode),
      ),
      DetailInfoRow(
        label: AppConstants.partNameText,
        value: _valueOrFallback(model.partName),
      ),
      DetailInfoRow(
        label: AppConstants.quantityRequiredText,
        value: _valueOrFallback(model.quantityRequired),
      ),
      DetailInfoRow(
        label: AppConstants.priceText,
        value: _formatCurrency(_parseAmount(model.partPrice)),
      ),
      DetailInfoRow(
        label: AppConstants.partRequestStatusText,
        value: model.partRequestStatusEnum.label,
      ),
    ];

    if (model.partRequestStatusEnum == JobCardPartRequestStatus.approved) {
      rows.addAll(<DetailInfoRow>[
        DetailInfoRow(
          label: AppConstants.issuedQuantityText,
          value:
              '${model.issuedQuantity} ${model.issuedQuantity == 1 ? AppConstants.singularUnitText : AppConstants.pluralUnitsText}',
        ),
        DetailInfoRow(
          label: AppConstants.stockBeforeIssueText,
          value:
              '${model.stockAvailableBeforeIssue} ${AppConstants.pluralUnitsText}',
        ),
        DetailInfoRow(
          label: AppConstants.stockAfterIssueText,
          value:
              '${model.stockAvailableAfterIssue} ${AppConstants.pluralUnitsText}',
        ),
      ]);
    }

    return rows;
  }

  List<JobCardTimelineItem> _buildTimelineItems(JobCardStatus status) {
    const List<JobCardTimelineItem> baseItems = <JobCardTimelineItem>[
      JobCardTimelineItem(
        title: AppConstants.timelineJobCardCreatedTitle,
        description: AppConstants.timelineJobCardCreatedDescription,
        timestamp: AppConstants.sampleTimelineTimestamp,
      ),
      JobCardTimelineItem(
        title: AppConstants.timelineDiagnosisStartedTitle,
        description: AppConstants.timelineDiagnosisStartedDescription,
        timestamp: AppConstants.sampleTimelineTimestamp,
      ),
      JobCardTimelineItem(
        title: AppConstants.timelineEstimateApprovedTitle,
        description: AppConstants.timelineEstimateApprovedDescription,
        timestamp: AppConstants.sampleTimelineTimestamp,
      ),
      JobCardTimelineItem(
        title: AppConstants.timelineWorkInProgressTitle,
        description: AppConstants.timelineWorkInProgressDescription,
        timestamp: AppConstants.sampleTimelineTimestamp,
      ),
      JobCardTimelineItem(
        title: AppConstants.timelineQualityCheckTitle,
        description: AppConstants.timelineQualityCheckDescription,
        timestamp: AppConstants.sampleTimelineTimestamp,
      ),
      JobCardTimelineItem(
        title: AppConstants.timelineReadyForPickupTitle,
        description: AppConstants.timelineReadyForPickupDescription,
        timestamp: AppConstants.sampleTimelineTimestamp,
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

  /// Toggle filter dropdown
  void toggleFilterDropdown() {
    showFilterDropdown = !showFilterDropdown;
    update();
  }

  /// Select filter
  void selectFilter(String filter) {
    selectedFilter = filter;
    showFilterDropdown = false;
    _filterJobCards();
    update();
  }

  /// Filter job cards based on selected filter
  void _filterJobCards() {
    Iterable<JobCard> results = jobCards;

    if (selectedFilter != AppConstants.uploadImageFilterAll) {
      final String pendingLabel = JobCardStatus.jobCardCreated.label
          .toLowerCase();
      final String diagnosisLabel = JobCardStatus.diagnosisStarted.label
          .toLowerCase();
      final String approvalLabel = JobCardStatus.sentForApproval.label
          .toLowerCase();
      final String testingLabel = JobCardStatus.testing.label.toLowerCase();
      final String completedLabel = JobCardStatus.completed.label.toLowerCase();
      switch (selectedFilter) {
        case AppConstants.uploadImageFilterToday:
          final String today = _dateFormatter.format(DateTime.now());
          results = results.where((JobCard card) => card.date == today);
          break;
        case AppConstants.uploadImageFilterPending:
          results = results.where(
            (JobCard card) =>
                card.statusLabel.toLowerCase() == pendingLabel ||
                card.statusLabel.toLowerCase() == diagnosisLabel ||
                card.statusLabel.toLowerCase() == approvalLabel,
          );
          break;
        case AppConstants.uploadImageFilterOnWorking:
          results = results.where(
            (JobCard card) =>
                card.status == JobCardStatus.workInProgress ||
                card.statusLabel.toLowerCase() == testingLabel,
          );
          break;
        case AppConstants.uploadImageFilterCompleted:
          results = results.where(
            (JobCard card) => card.statusLabel.toLowerCase() == completedLabel,
          );
          break;
      }
    }

    final String query = searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      results = results.where((JobCard card) {
        return card.jobId.toLowerCase().contains(query) ||
            card.customerName.toLowerCase().contains(query) ||
            card.vehicleNumber.toLowerCase().contains(query) ||
            card.statusLabel.toLowerCase().contains(query);
      });
    }

    filteredJobCards = results.toList();
  }

  /// Get status color
  Color getStatusColor(String status) {
    switch (JobCardStatusX.fromValue(status)) {
      case JobCardStatus.jobCardCreated:
        return ColorConstants.blue;
      case JobCardStatus.diagnosisStarted:
        return ColorConstants.orange;
      case JobCardStatus.sentForApproval:
        return ColorConstants.red;
      case JobCardStatus.estimationDeclined:
        return ColorConstants.redAccent;
      case JobCardStatus.estimateApproved:
      case JobCardStatus.workInProgress:
        return ColorConstants.purple;
      case JobCardStatus.testing:
        return ColorConstants.teal;
      case JobCardStatus.completed:
        return ColorConstants.green;
    }
  }

  void onHomeTap() {
    if (!isUploadImageMode) {
      return;
    }

    isUploadImageMode = false;
    update();
  }

  /// Handle notification tap
  void onNotificationTap() {
    Get.toNamed(RoutesConstants.notificationsScreen);
  }

  /// Handle profile tap
  void onProfileTap() {
    Get.toNamed(RoutesConstants.profileScreen);
  }

  /// Handle scan tap
  void onScanTap() {
    if (isUploadImageMode) {
      return;
    }

    isUploadImageMode = true;
    update();
  }

  void onSearchChanged(String value) {
    _filterJobCards();
    update();
  }

  /// Handle add tap
  void onAddTap() {
    // TODO: Navigate to add item screen
    Get.snackbar(
      AppConstants.addSnackbarTitle,
      AppConstants.addFunctionalityComingSoonText,
    );
  }

  Future<void> onJobCardTap(JobCard jobCard) async {
    if (isUploadImageMode) {
      await captureImageForJob(jobCard);
      return;
    }

    Get.toNamed(RoutesConstants.jobCardDetailsScreen, arguments: jobCard);
  }

  Future<void> captureImageForJob(JobCard jobCard) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) {
        return;
      }

      await onImageCaptured(jobCard, image);
    } catch (error) {
      log('Error capturing image for ${jobCard.jobId}: $error');
      Get.snackbar(
        AppConstants.cameraErrorTitle,
        AppConstants.cameraUnavailableText,
      );
    }
  }

  Future<void> onImageCaptured(JobCard jobCard, XFile image) async {
    log('Captured image for ${jobCard.jobId}: ${image.path}');
    if (jobCard.recordId.trim().isEmpty) {
      Get.snackbar(
        AppConstants.uploadFailedTitle,
        AppConstants.jobCardRecordNotFoundText,
      );
      return;
    }
    _showUploadLoader();
    try {
      await _jobCardService.addJobCardImage(jobCard.recordId, image);
      if (Get.isDialogOpen == true) {
        Get.back<void>();
      }
      Get.snackbar(
        AppConstants.uploadedTitle,
        '${AppConstants.imageAddedToJobTextPrefix}${jobCard.jobId}.',
      );
      await refreshData();
      final JobCard updatedJobCard = jobCards.firstWhere(
        (JobCard card) => card.recordId == jobCard.recordId,
        orElse: () => jobCard,
      );
      Get.toNamed(
        RoutesConstants.jobCardDetailsScreen,
        arguments: updatedJobCard,
      );
    } catch (error) {
      if (Get.isDialogOpen == true) {
        Get.back<void>();
      }
      log('Error uploading image for ${jobCard.jobId}: $error');
      Get.snackbar(
        AppConstants.uploadFailedTitle,
        AppConstants.unableToAddImageToJobCardText,
      );
    }
  }

  void _showUploadLoader() {
    Get.dialog<void>(
      PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: ColorConstants.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: const Row(
            children: <Widget>[
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(width: 16),
              Expanded(child: Text(AppConstants.uploadImageLoadingText)),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Handle view all activity tap
  void onViewAllActivityTap() {
    // TODO: Navigate to activity history screen
    Get.snackbar(
      AppConstants.activityTitle,
      AppConstants.activityHistoryComingSoonText,
    );
  }

  /// Refresh data
  Future<void> refreshData() async {
    try {
      _loadUserData();
      _loadStats();
      _loadRecentActivity();
      _listenJobCards();
      _filterJobCards();
      update();
      await Future<void>.delayed(const Duration(milliseconds: 350));
    } catch (e) {
      log('Error refreshing data: $e');
    }
  }

  /// Logout user
  void logout() async {
    try {
      await AuthService.to.signOutAndRedirectToLogin();
    } catch (e) {
      log('Error during logout: $e');
      Get.snackbar(AppConstants.errorTitle, AppConstants.failedToLogoutText);
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    _jobCardSubscription?.cancel();
    super.onClose();
  }
}
