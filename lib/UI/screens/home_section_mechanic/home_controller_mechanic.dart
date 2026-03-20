import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_models.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// JOB CARD MODEL
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class JobCard {
  final String jobId;
  final String status;
  final String customerName;
  final String vehicleNumber;
  final String price;
  final String date;
  final String imageUrl;
  final JobCardDetailsData details;

  JobCard({
    required this.jobId,
    required this.status,
    required this.customerName,
    required this.vehicleNumber,
    required this.price,
    required this.date,
    required this.imageUrl,
    required this.details,
  });
}

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/// HOME CONTROLLER
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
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
    _jobCardSubscription =
        _jobCardService.watchJobCards().listen((List<JobCardCreationModel> data) {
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
    final String jobId =
        model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id;
    final int totalAmount =
        _parseAmount(model.laborCost) + _parseAmount(model.partsCost);
    final String price = _formatCurrency(totalAmount);
    final String date = model.createdAt == null
        ? AppConstants.noInformationYet.tr
        : _dateFormatter.format(model.createdAt!);
    final String status = _statusLabel(model.status);

    return JobCard(
      jobId: jobId,
      status: status,
      customerName: model.customerName,
      vehicleNumber: model.vehicleNumber,
      price: price,
      date: date,
      imageUrl: model.workRequestedImageUrl,
      details: _buildJobCardDetailsFromModel(model, status, price),
    );
  }

  JobCardDetailsData _buildJobCardDetailsFromModel(
    JobCardCreationModel model,
    String headingStatus,
    String total,
  ) {
    final double progressValue = _progressValueForStatus(model.status);
    final String progressLabel = _progressLabelForStatus(model.status);
    return JobCardDetailsData(
      headingStatus: headingStatus,
      elapsedTime: '01 : 20 : 11',
      progressLabel: progressLabel,
      progressValue: progressValue,
      customerInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: 'Customer name',
          value: _valueOrFallback(model.customerName),
        ),
        DetailInfoRow(
          label: 'Email',
          value: _valueOrFallback(model.email),
        ),
        DetailInfoRow(
          label: 'Mobile no.',
          value: _valueOrFallback(model.mobileNumber),
        ),
        DetailInfoRow(
          label: 'Address',
          value: _valueOrFallback(model.address),
        ),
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
        imageCount: model.workRequestedImageUrl.isNotEmpty ? 1 : 0,
        imageUrls: model.workRequestedImageUrl.isNotEmpty
            ? <String>[model.workRequestedImageUrl]
            : const <String>[],
      ),
      notes: const <JobCardNote>[],
      timeline: _buildTimelineItems(headingStatus),
      partsInfo: <DetailInfoRow>[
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

  double _progressValueForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 1;
      case 'testing':
        return 0.8;
      case 'pending':
      default:
        return 0.3;
    }
  }

  String _progressLabelForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return '6h';
      case 'testing':
        return '4h';
      case 'pending':
      default:
        return '1h';
    }
  }

  List<JobCardTimelineItem> _buildTimelineItems(String currentStage) {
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
        title: 'Quality Check',
        description: 'Test drive complete; all systems green.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Ready for Pickup',
        description: 'Vehicle cleaned and parked in pickup area.',
        timestamp: '2025-12-09 / 09:30',
      ),
    ];

    final Map<String, int> stageIndex = <String, int>{
      'Inspection': 0,
      'Approval': 2,
      'Diagnosis': 1,
      'Repairing': 3,
      'Testing': 4,
      'Completed': 5,
    };

    final int currentIndex = stageIndex[currentStage] ?? 0;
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

    if (selectedFilter != 'All') {
      final String pendingLabel =
          AppConstants.pendingStatusText.tr.toLowerCase();
      final String testingLabel =
          AppConstants.testingStatusText.tr.toLowerCase();
      final String completedLabel =
          AppConstants.completedStatusText.tr.toLowerCase();
      switch (selectedFilter) {
        case 'Today':
          final String today = _dateFormatter.format(DateTime.now());
          results = results.where((JobCard card) => card.date == today);
          break;
        case 'Pending':
          results = results.where(
            (JobCard card) =>
                card.status.toLowerCase() == pendingLabel ||
                card.status.toLowerCase() == 'new' ||
                card.status.toLowerCase() == 'diagnosis' ||
                card.status.toLowerCase() == 'approval required',
          );
          break;
        case 'On working':
          results = results.where(
            (JobCard card) =>
                card.status.toLowerCase() == testingLabel ||
                card.status.toLowerCase() == 'repairing' ||
                card.status.toLowerCase() == 'on working' ||
                card.status.toLowerCase() == 'testing',
          );
          break;
        case 'Completed':
          results = results.where(
            (JobCard card) => card.status.toLowerCase() == completedLabel,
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
            card.status.toLowerCase().contains(query);
      });
    }

    filteredJobCards = results.toList();
  }

  /// Get status color
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return Colors.blue;
      case 'diagnosis':
        return Colors.orange;
      case 'approval required':
        return Colors.red;
      case 'repairing':
        return Colors.purple;
      case 'testing':
        return Colors.teal;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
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
    Get.snackbar('Add', 'Add functionality coming soon!');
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
      Get.snackbar('Camera error', 'Unable to open camera right now.');
    }
  }

  Future<void> onImageCaptured(JobCard jobCard, XFile image) async {
    log('Captured image for ${jobCard.jobId}: ${image.path}');
    // TODO: Add your image processing callback here.
    Get.snackbar('Image captured', 'Captured image for ${jobCard.jobId}.');
  }

  /// Handle view all activity tap
  void onViewAllActivityTap() {
    // TODO: Navigate to activity history screen
    Get.snackbar('Activity', 'Activity history coming soon!');
  }

  /// Refresh data
  Future<void> refreshData() async {
    isLoading = true;
    update();
    try {
      await Future.delayed(const Duration(seconds: 1));
      _loadUserData();
      _loadStats();
      _loadRecentActivity();
    } catch (e) {
      log('Error refreshing data: $e');
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Logout user
  void logout() async {
    try {
      await AuthService.to.signOutAndRedirectToLogin();
    } catch (e) {
      log('Error during logout: $e');
      Get.snackbar('Error', 'Failed to logout');
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    _jobCardSubscription?.cancel();
    super.onClose();
  }
}
