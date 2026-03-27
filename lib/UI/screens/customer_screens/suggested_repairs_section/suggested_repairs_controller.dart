import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/customer_home_models.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:intl/intl.dart';

class SuggestedRepairsController extends GetxController {
  final JobCardService _jobCardService = JobCardService();
  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;
  final List<SuggestedRepairCard> repairs = <SuggestedRepairCard>[];

  String userEmail = '';
  String userName = '';

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _listenJobCards();
  }

  void _loadUserData() {
    try {
      final user = AuthService.to.firebaseUser.value;
      if (user != null) {
        userEmail = (user.email ?? '').trim();
        userName = user.displayName ?? user.email ?? 'User';
      }
    } catch (error) {
      log('Error loading customer identity: $error');
    }
  }

  void _listenJobCards() {
    _jobCardSubscription?.cancel();
    _jobCardSubscription =
        _jobCardService.watchJobCards().listen((List<JobCardCreationModel> data) {
      repairs
        ..clear()
        ..addAll(
          data
              .where(_isMatchingCustomer)
              .where(_isSuggestedRepairJob)
              .map(_mapJobCardToRepair),
        );
      update();
    });
  }

  bool _isMatchingCustomer(JobCardCreationModel model) {
    if (userEmail.trim().isEmpty) {
      return false;
    }
    return model.email.trim().toLowerCase() == userEmail.trim().toLowerCase();
  }

  bool _isSuggestedRepairJob(JobCardCreationModel model) {
    if (model.recommendedService.trim().isEmpty) {
      return false;
    }
    return model.statusEnum == JobCardStatus.sentForApproval ||
        model.statusEnum == JobCardStatus.estimateApproved ||
        model.statusEnum == JobCardStatus.estimationDeclined;
  }

  SuggestedRepairCard _mapJobCardToRepair(JobCardCreationModel model) {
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

  JobCard buildJobCardFromRepair(SuggestedRepairCard repair) {
    final JobCardCreationModel model = repair.jobCard;
    final String totalCost = _formatCurrency(
      _parseAmount(model.laborCost) + _parseAmount(model.partsCost),
    );

    return JobCard(
      recordId: model.id,
      jobId: repair.jobId,
      status: model.statusEnum,
      customerName:
          userName.isEmpty ? AppConstants.defaultUserNameText.tr : userName,
      vehicleNumber: model.vehicleNumber,
      price: totalCost,
      date: model.createdAt == null
          ? AppConstants.noInformationYet.tr
          : DateFormat('dd MMM yyyy').format(model.createdAt!),
      imageUrl: model.workRequestedImageUrl,
      diagnosisDurationSeconds: model.diagnosisDurationSeconds,
      repairDurationSeconds: model.repairDurationSeconds,
      activeTimerType: model.activeTimerType,
      activeTimerStartedAt: model.activeTimerStartedAt,
      declineReasons: model.declineReasons,
      details: JobCardDetailsData(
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
          DetailInfoRow(label: 'Brand name', value: _valueOrFallback(model.brandName)),
          DetailInfoRow(label: 'Vehicle type', value: _valueOrFallback(model.vehicleType)),
          DetailInfoRow(label: 'Vehicle no.', value: _valueOrFallback(model.vehicleNumber)),
          DetailInfoRow(label: 'Fuel type', value: _valueOrFallback(model.fuelType)),
          DetailInfoRow(label: 'Vehicle make', value: _valueOrFallback(model.vehicleMake)),
          DetailInfoRow(
            label: 'Year of Manufacture',
            value: _valueOrFallback(model.yearOfManufacture),
          ),
        ],
        workDetails: WorkRequestedDetails(
          serviceType: _valueOrFallback(model.serviceType),
          serviceName: _valueOrFallback(model.recommendedService),
          complaint: _valueOrFallback(model.recommendationReason),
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
      ),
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
    super.onClose();
  }
}
