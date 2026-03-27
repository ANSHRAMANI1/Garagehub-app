import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/customer_home_models.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/auth_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';

class VehicleServiceHistoryController extends GetxController {
  final JobCardService _jobCardService = JobCardService();
  final DateFormat _dateFormatter = DateFormat('dd MMM yyyy');
  final List<CustomerVehicleCard> currentVehicles = <CustomerVehicleCard>[];
  final List<VehicleHistoryEntry> serviceHistory = <VehicleHistoryEntry>[];
  final Map<String, JobCardCreationModel> _jobsById =
      <String, JobCardCreationModel>{};

  StreamSubscription<List<JobCardCreationModel>>? _jobCardSubscription;
  String userEmail = '';
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _listenJobCards();
  }

  void _loadUserData() {
    final user = AuthService.to.firebaseUser.value;
    userEmail = (user?.email ?? '').trim().toLowerCase();
  }

  void _listenJobCards() {
    if (userEmail.isEmpty) {
      currentVehicles.clear();
      serviceHistory.clear();
      update();
      return;
    }

    isLoading = true;
    update();

    _jobCardSubscription?.cancel();
    _jobCardSubscription =
        _jobCardService.watchJobCards().listen((List<JobCardCreationModel> data) {
      final List<JobCardCreationModel> customerJobs = data
          .where(
            (JobCardCreationModel model) =>
                model.email.trim().toLowerCase() == userEmail,
          )
          .toList();

      _jobsById
        ..clear()
        ..addEntries(
          customerJobs.map(
            (JobCardCreationModel model) => MapEntry<String, JobCardCreationModel>(
              _jobIdFor(model),
              model,
            ),
          ),
        );

      currentVehicles
        ..clear()
        ..addAll(
          customerJobs.where(_isActiveCustomerJob).map(_mapJobCardToVehicle),
        );

      serviceHistory
        ..clear()
        ..addAll(
          customerJobs.where(_isHistoryCustomerJob).map(_mapJobCardToHistoryEntry),
        );

      isLoading = false;
      update();
    });
  }

  bool _isActiveCustomerJob(JobCardCreationModel model) {
    switch (model.statusEnum) {
      case JobCardStatus.jobCardCreated:
      case JobCardStatus.diagnosisStarted:
      case JobCardStatus.sentForApproval:
      case JobCardStatus.estimateApproved:
      case JobCardStatus.workInProgress:
      case JobCardStatus.testing:
        return true;
      case JobCardStatus.estimationDeclined:
      case JobCardStatus.completed:
        return false;
    }
  }

  bool _isHistoryCustomerJob(JobCardCreationModel model) {
    return model.statusEnum == JobCardStatus.completed ||
        model.statusEnum == JobCardStatus.estimationDeclined;
  }

  CustomerVehicleCard _mapJobCardToVehicle(JobCardCreationModel model) {
    return CustomerVehicleCard(
      jobCard: model,
      jobId: _jobIdFor(model),
      status: model.statusEnum.label,
      vehicleNumber: model.vehicleNumber,
      vehicleModel: _vehicleModelFor(model),
      fuelType: model.fuelType,
      currentStageIndex: model.statusEnum.timelineStageIndex,
    );
  }

  VehicleHistoryEntry _mapJobCardToHistoryEntry(JobCardCreationModel model) {
    return VehicleHistoryEntry(
      jobId: _jobIdFor(model),
      status: model.statusEnum.label,
      vehicleNumber: model.vehicleNumber,
      vehicleModel: _vehicleModelFor(model),
      fuelType: model.fuelType,
      garageName: 'shree auto garage',
      date: model.createdAt == null
          ? AppConstants.noInformationYet.tr
          : _dateFormatter.format(model.createdAt!),
    );
  }

  JobCard buildJobCardFromCurrent(CustomerVehicleCard card) {
    final JobCardCreationModel model = card.jobCard;
    return JobCard(
      recordId: model.id,
      jobId: card.jobId,
      status: model.statusEnum,
      customerName: model.customerName,
      vehicleNumber: card.vehicleNumber,
      price: _buildPrice(model),
      date: model.createdAt == null
          ? AppConstants.noInformationYet.tr
          : _dateFormatter.format(model.createdAt!),
      imageUrl: model.workRequestedImageUrl,
      diagnosisDurationSeconds: model.diagnosisDurationSeconds,
      repairDurationSeconds: model.repairDurationSeconds,
      activeTimerType: model.activeTimerType,
      activeTimerStartedAt: model.activeTimerStartedAt,
      declineReasons: model.declineReasons,
      details: _buildJobCardDetails(
        model: model,
        vehicleNumber: card.vehicleNumber,
        vehicleModel: card.vehicleModel,
        fuelType: card.fuelType,
        currentStageIndex: card.currentStageIndex,
      ),
    );
  }

  JobCard buildJobCardFromHistory(VehicleHistoryEntry entry) {
    final JobCardCreationModel model =
        _jobsById[entry.jobId] ??
        JobCardCreationModel(
          jobCardNumber: entry.jobId,
          status: JobCardStatusX.fromValue(entry.status).value,
          customerName: '',
          vehicleNumber: entry.vehicleNumber,
          brandName: entry.vehicleModel,
          fuelType: entry.fuelType,
        );

    return JobCard(
      recordId: model.id,
      jobId: entry.jobId,
      status: model.statusEnum,
      customerName: model.customerName,
      vehicleNumber: entry.vehicleNumber,
      price: _buildPrice(model),
      date: entry.date,
      imageUrl: model.workRequestedImageUrl,
      diagnosisDurationSeconds: model.diagnosisDurationSeconds,
      repairDurationSeconds: model.repairDurationSeconds,
      activeTimerType: model.activeTimerType,
      activeTimerStartedAt: model.activeTimerStartedAt,
      declineReasons: model.declineReasons,
      details: _buildJobCardDetails(
        model: model,
        vehicleNumber: entry.vehicleNumber,
        vehicleModel: entry.vehicleModel,
        fuelType: entry.fuelType,
        currentStageIndex: model.statusEnum.timelineStageIndex,
      ),
    );
  }

  JobCardDetailsData _buildJobCardDetails({
    required JobCardCreationModel model,
    required String vehicleNumber,
    required String vehicleModel,
    required String fuelType,
    required int currentStageIndex,
  }) {
    return JobCardDetailsData(
      headingStatus: model.statusEnum.label,
      elapsedTime: '01 : 20 : 11',
      progressLabel: model.statusEnum.progressLabel,
      progressValue: model.statusEnum.progressValue,
      customerInfo: const <DetailInfoRow>[
        DetailInfoRow(label: 'Garage name', value: 'Shree Auto garage'),
        DetailInfoRow(label: 'Contact Number', value: '9999977891'),
        DetailInfoRow(label: 'Address', value: '123, katargam, surat'),
      ],
      vehicleInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: 'Brand name',
          value: _valueOrFallback(model.brandName, fallback: vehicleModel),
        ),
        DetailInfoRow(
          label: 'Vehicle type',
          value: _valueOrFallback(model.vehicleType),
        ),
        DetailInfoRow(label: 'Vehicle no.', value: vehicleNumber),
        DetailInfoRow(
          label: 'Fuel type',
          value: _valueOrFallback(fuelType),
        ),
        DetailInfoRow(label: 'Vehicle make', value: vehicleModel),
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
      timeline: _buildTimelineItems(currentStageIndex),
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
        CostInfoRow(
          label: 'Total',
          value: _buildPrice(model),
          isHighlighted: true,
        ),
      ],
    );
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

  String _buildPrice(JobCardCreationModel model) {
    return _formatCurrency(
      _parseAmount(model.laborCost) + _parseAmount(model.partsCost),
    );
  }

  String _jobIdFor(JobCardCreationModel model) {
    return model.jobCardNumber.isNotEmpty ? model.jobCardNumber : model.id;
  }

  String _vehicleModelFor(JobCardCreationModel model) {
    return model.brandName.isNotEmpty ? model.brandName : model.vehicleMake;
  }

  String _valueOrFallback(String value, {String? fallback}) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    if (fallback != null && fallback.trim().isNotEmpty) {
      return fallback.trim();
    }
    return AppConstants.noInformationYet.tr;
  }

  @override
  void onClose() {
    _jobCardSubscription?.cancel();
    super.onClose();
  }
}
