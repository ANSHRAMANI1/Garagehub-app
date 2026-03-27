import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/app_notification_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';
import 'package:intl/intl.dart';

class NotificationNavigationService {
  NotificationNavigationService({JobCardService? jobCardService})
    : _jobCardService = jobCardService ?? JobCardService();

  static final NotificationNavigationService instance =
      NotificationNavigationService();

  final JobCardService _jobCardService;

  Future<void> openNotification({
    required String referenceId,
    required String referenceType,
    String notificationId = '',
  }) async {
    if (notificationId.trim().isNotEmpty &&
        Get.isRegistered<AppNotificationService>()) {
      await AppNotificationService.to.markAsRead(notificationId);
    }

    if (referenceType.trim() != 'job_card' || referenceId.trim().isEmpty) {
      return;
    }

    final JobCardCreationModel? model = await _jobCardService.fetchJobCardById(
      referenceId,
    );
    if (model == null) {
      Get.snackbar('Unavailable', 'Unable to open this job card right now.');
      return;
    }

    final String role = await _currentRole();
    if (role == AppConstants.receptionistText.toLowerCase()) {
      Get.toNamed(
        RoutesConstants.receptionistJobCardDetailsScreen,
        arguments: <String, dynamic>{'jobCard': model},
      );
      return;
    }

    final JobCard jobCard = _buildJobCard(model);
    if (role == AppConstants.customerText.toLowerCase()) {
      Get.toNamed(
        RoutesConstants.jobCardDetailsScreen,
        arguments: <String, dynamic>{
          'jobCard': jobCard,
          'isCustomerView': true,
        },
      );
      return;
    }

    if (role == AppConstants.inventoryManagerRoleText.toLowerCase() ||
        role == 'inventory manager' ||
        role == 'inventory_manager') {
      Get.toNamed(
        RoutesConstants.jobCardDetailsScreen,
        arguments: <String, dynamic>{
          'jobCard': jobCard,
          'viewMode': 'inventoryManager',
        },
      );
      return;
    }

    Get.toNamed(RoutesConstants.jobCardDetailsScreen, arguments: jobCard);
  }

  Future<String> _currentRole() async {
    try {
      final UserProfileData profile = await ProfileService.to.getProfile();
      return profile.role.trim().toLowerCase();
    } catch (_) {
      return '';
    }
  }

  JobCard _buildJobCard(JobCardCreationModel model) {
    final int totalAmount =
        _parseAmount(model.laborCost) + _parseAmount(model.partsCost);
    final String total = _formatCurrency(totalAmount);

    return JobCard(
      recordId: model.id,
      jobId: model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id,
      status: model.statusEnum,
      customerName: model.customerName,
      vehicleNumber: model.vehicleNumber,
      price: total,
      date: model.createdAt == null
          ? AppConstants.noInformationYet.tr
          : DateFormat('dd MMM yyyy').format(model.createdAt!),
      imageUrl: model.workRequestedImageUrl,
      diagnosisDurationSeconds: model.diagnosisDurationSeconds,
      repairDurationSeconds: model.repairDurationSeconds,
      activeTimerType: model.activeTimerType,
      activeTimerStartedAt: model.activeTimerStartedAt,
      declineReasons: model.declineReasons,
      partRequestStatus: model.partRequestStatusEnum,
      inventoryPartId: model.inventoryPartId,
      issuedQuantity: model.issuedQuantity,
      stockAvailableBeforeIssue: model.stockAvailableBeforeIssue,
      stockAvailableAfterIssue: model.stockAvailableAfterIssue,
      partRequestedAt: model.partRequestedAt,
      partApprovedAt: model.partApprovedAt,
      details: JobCardDetailsData(
        headingStatus: model.statusEnum.label,
        elapsedTime: _formatDuration(
          Duration(seconds: model.diagnosisDurationSeconds),
        ),
        progressLabel: model.statusEnum.progressLabel,
        progressValue: model.statusEnum.progressValue,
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
          serviceName: _valueOrFallback(
            model.recommendedService.isNotEmpty
                ? model.recommendedService
                : model.serviceType,
          ),
          complaint: _valueOrFallback(model.customerComplaint),
          imageCount: model.resolvedWorkRequestedImageUrls.length,
          imageUrls: model.resolvedWorkRequestedImageUrls,
        ),
        notes: model.notes,
        timeline: _buildTimelineItems(model.statusEnum),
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
      ),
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
        description: 'Vehicle moved to the service bay.',
        timestamp: '2025-12-09 / 10:00',
      ),
      JobCardTimelineItem(
        title: 'Estimate Approved',
        description: 'Estimate was reviewed by the customer.',
        timestamp: '2025-12-09 / 11:30',
      ),
      JobCardTimelineItem(
        title: 'Work In Progress',
        description: 'Repair work is underway.',
        timestamp: '2025-12-09 / 12:00',
      ),
      JobCardTimelineItem(
        title: 'Completed',
        description: 'Vehicle service completed successfully.',
        timestamp: '2025-12-09 / 16:30',
      ),
      JobCardTimelineItem(
        title: 'Ready for Pickup',
        description: 'Vehicle is ready for customer handover.',
        timestamp: '2025-12-09 / 17:00',
      ),
    ];

    final int safeIndex = status.timelineStageIndex.clamp(
      0,
      baseItems.length - 1,
    );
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

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  String _formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')} : '
        '${minutes.toString().padLeft(2, '0')} : '
        '${seconds.toString().padLeft(2, '0')}';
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
}
