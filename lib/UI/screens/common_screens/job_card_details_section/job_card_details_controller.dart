import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/job_card_invoice_pdf_service.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

class JobCardDetailsController extends GetxController {
  late JobCard jobCard;
  late JobCardDetailsData details;
  final ScrollController scrollController = ScrollController();
  final TextEditingController noteTextController = TextEditingController();
  final TextEditingController suggestedRepairController =
      TextEditingController();
  final TextEditingController recommendationReasonController =
      TextEditingController();
  final TextEditingController laborCostController = TextEditingController();
  final TextEditingController partsCostController = TextEditingController();
  final TextEditingController partNameController = TextEditingController();
  final TextEditingController partCodeController = TextEditingController();
  final TextEditingController quantityRequiredController =
      TextEditingController();
  final TextEditingController partPriceController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final JobCardService _jobCardService = JobCardService();
  final JobCardInvoicePdfService _invoicePdfService = JobCardInvoicePdfService();
  late final List<JobCardNote> savedNotes;
  late JobCardStatus currentStatus;
  String? selectedVehicleImagePath;
  bool isCustomerView = false;
  bool isInventoryManagerView = false;
  bool showDeclineReasons = false;
  bool isSavingSuggestedRepair = false;
  bool isActionInProgress = false;
  String activeActionKey = '';
  bool isInvoiceDownloading = false;
  final Set<String> selectedDeclineReasons = <String>{};
  bool isDiagnosisRunning = false;
  bool isRepairRunning = false;
  late Duration diagnosisElapsed;
  Timer? _diagnosisTimer;

  @override
  void onInit() {
    super.onInit();
    final dynamic args = Get.arguments;
    if (args is JobCard) {
      jobCard = args;
      isCustomerView = false;
    } else if (args is Map) {
      jobCard = args['jobCard'] as JobCard;
      isCustomerView = args['isCustomerView'] == true;
      isInventoryManagerView = args['viewMode'] == 'inventoryManager';
    } else {
      throw ArgumentError('JobCardDetailsScreen requires a JobCard argument');
    }
    details = jobCard.details;
    currentStatus = jobCard.status;
    isDiagnosisRunning = currentStatus == JobCardStatus.diagnosisStarted;
    isRepairRunning = currentStatus == JobCardStatus.workInProgress;
    diagnosisElapsed = _parseElapsed(details.elapsedTime);
    savedNotes = List<JobCardNote>.from(details.notes);
    _hydrateSuggestedRepairDraft();
  }

  void onStatusTimelineTap() {
    Get.toNamed(RoutesConstants.statusTimelineScreen, arguments: jobCard);
  }

  String get elapsedTimeLabel => _formatDuration(diagnosisElapsed);

  String get currentStatusLabel => currentStatus.label;

  String get headingStatusLabel => currentStatus.label;

  double get progressValue => currentStatus.progressValue;

  String get progressLabel => currentStatus.progressLabel;

  bool get showCustomerApprovalActions =>
      isCustomerView && currentStatus.needsCustomerDecision;

  bool get isCompletedStatus => currentStatus == JobCardStatus.completed;

  bool get showDiagnosisAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      currentStatus.canMechanicManageDiagnosis;

  bool get showRepairAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      currentStatus.canMechanicManageRepair;

  bool get showSendForApprovalAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      (currentStatus == JobCardStatus.diagnosisStarted ||
          currentStatus == JobCardStatus.estimationDeclined);

  bool get showSendForTestingAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      currentStatus == JobCardStatus.workInProgress;

  bool get showCompleteTestingAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      currentStatus == JobCardStatus.testing;

  bool get showBottomMechanicPrimaryAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      currentStatus != JobCardStatus.estimationDeclined &&
      currentStatus != JobCardStatus.completed;

  bool get showSendPartRequestAction =>
      !isCustomerView &&
      !isInventoryManagerView &&
      currentStatus == JobCardStatus.estimateApproved &&
      jobCard.partRequestStatus == JobCardPartRequestStatus.none;

  bool get showApprovePartRequestAction =>
      isInventoryManagerView &&
      jobCard.partRequestStatus == JobCardPartRequestStatus.requested;

  bool get canEditSuggestedRepair =>
      !isCustomerView &&
      !isInventoryManagerView &&
      (currentStatus == JobCardStatus.diagnosisStarted ||
          currentStatus == JobCardStatus.estimationDeclined);

  bool get hasSuggestedRepairData =>
      recommendationReasonController.text.trim().isNotEmpty ||
      ((canEditSuggestedRepair ||
              currentStatus == JobCardStatus.sentForApproval ||
              currentStatus == JobCardStatus.estimateApproved ||
              currentStatus == JobCardStatus.estimationDeclined) &&
          suggestedRepairController.text.trim().isNotEmpty);

  List<DetailInfoRow> get suggestedRepairInfo => <DetailInfoRow>[
        DetailInfoRow(
          label: AppConstants.recommendedServiceLabelText.tr,
          value: _valueOrFallback(suggestedRepairController.text),
        ),
        DetailInfoRow(
          label: AppConstants.recommendationReasonLabelText.tr,
          value: _valueOrFallback(recommendationReasonController.text),
        ),
      ];

  Future<void> onCustomerApprove() async {
    await _updateStatus(
      JobCardStatus.estimateApproved,
      successTitle: 'Approved',
      successMessage: 'Estimate approved successfully',
    );
  }

  Future<void> onCustomerDecline() async {
    await _updateStatus(
      JobCardStatus.estimationDeclined,
      successTitle: 'Declined',
      successMessage: 'Estimate declined successfully',
    );
  }

  void onDownloadInvoice() {
    _downloadInvoice();
  }

  Future<void> _downloadInvoice() async {
    if (isInvoiceDownloading) {
      return;
    }

    Get.snackbar(
      AppConstants.downloadInvoiceText.tr,
      AppConstants.downloadPreparingText.tr,
    );
    isInvoiceDownloading = true;
    update();

    try {
      final file = await _invoicePdfService.saveInvoicePdf(jobCard);
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path)],
          subject: '${AppConstants.downloadInvoiceText.tr} ${jobCard.jobId}',
          text: '${AppConstants.downloadInvoiceText.tr} ${jobCard.jobId}',
        ),
      );
    } catch (_) {
      Get.snackbar(
        AppConstants.errorText.tr,
        AppConstants.estimatePdfDownloadFailedText.tr,
      );
    } finally {
      isInvoiceDownloading = false;
      update();
    }
  }

  void toggleDeclineReasons() {
    showDeclineReasons = !showDeclineReasons;
    update();
    if (showDeclineReasons) {
      _scrollToBottom();
    }
  }

  List<String> get declineReasons => <String>[
        AppConstants.declineReasonNotNeeded.tr,
        AppConstants.declineReasonTooCostly.tr,
        AppConstants.declineReasonAlreadyRepaired.tr,
        AppConstants.declineReasonOther.tr,
      ];

  void toggleDeclineReason(String reason) {
    if (selectedDeclineReasons.contains(reason)) {
      selectedDeclineReasons.remove(reason);
    } else {
      selectedDeclineReasons.add(reason);
    }
    update();
  }

  void prepareAddNoteSheet() {
    noteTextController.clear();
    selectedVehicleImagePath = null;
    update();
  }

  Future<void> onPickVehicleImage(ImageSource source) async {
    final XFile? selectedFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (selectedFile == null) {
      return;
    }
    selectedVehicleImagePath = selectedFile.path;
    update();
  }

  Future<void> onSaveNoteTap() async {
    final String note = noteTextController.text.trim();
    if (note.isEmpty && selectedVehicleImagePath == null) {
      Get.snackbar('Missing note', 'Add a note or vehicle image first');
      return;
    }
    savedNotes.insert(
      0,
      JobCardNote(
        note: note,
        imagePath: selectedVehicleImagePath,
        createdLabel: 'Just now',
      ),
    );
    if (jobCard.recordId.trim().isNotEmpty) {
      try {
        await _jobCardService.updateJobCardNotes(jobCard.recordId, savedNotes);
      } catch (_) {
        Get.snackbar('Error', 'Unable to save note');
        return;
      }
    }
    _rebuildLocalJobCard();
    update();
    Get.back();
    Get.snackbar('Saved', 'Note saved successfully');
  }

  Future<void> onSaveSuggestedRepairTap() async {
    if (isActionInProgress) {
      return;
    }
    await _persistSuggestedRepairDraft(
      successTitle: 'Saved',
      successMessage: 'Suggested repair updated',
    );
  }

  Future<void> onSendForApprovalTap() async {
    if (isActionInProgress) {
      return;
    }
    if (currentStatus == JobCardStatus.diagnosisStarted) {
      _stopDiagnosisTimer();
    }
    final bool didSave = await _persistSuggestedRepairDraft(
      successTitle: 'Saved',
      successMessage: 'Suggested repair updated',
      showToast: false,
      requireEstimatedCost: true,
    );
    if (!didSave) {
      return;
    }
    await _updateStatus(
      JobCardStatus.sentForApproval,
      successTitle: 'Sent',
      successMessage: 'Job card sent for approval',
    );
  }

  Future<void> onSendForTestingTap() async {
    if (isActionInProgress) {
      return;
    }
    _stopRepairTimer();
    await _updateStatus(
      JobCardStatus.testing,
      successTitle: 'Sent',
      successMessage: 'Job card sent for testing',
    );
  }

  Future<void> onCompleteTestingTap() async {
    if (isActionInProgress) {
      return;
    }
    await _updateStatus(
      JobCardStatus.completed,
      successTitle: 'Completed',
      successMessage: 'Testing completed successfully',
    );
  }

  Future<void> onSendPartRequestTap() async {
    if (isActionInProgress) {
      return;
    }
    final String partName = partNameController.text.trim();
    final String quantityRequired = quantityRequiredController.text.trim();
    if (partName.isEmpty) {
      Get.snackbar(
        'Missing part',
        'Add a part name before sending the part request',
      );
      return;
    }
    if (quantityRequired.isEmpty) {
      Get.snackbar(
        'Missing quantity',
        'Add the quantity required before sending the part request',
      );
      return;
    }
    if (jobCard.recordId.trim().isEmpty) {
      Get.snackbar('Error', 'Job card record was not found');
      return;
    }
    try {
      _setActionLoading('send_part_request', true);
      await _jobCardService.updatePartRequestStatus(
        jobCard.recordId,
        JobCardPartRequestStatus.requested,
      );
      _rebuildLocalJobCard(
        partRequestStatus: JobCardPartRequestStatus.requested,
      );
      update();
      Get.snackbar('Sent', 'Part request sent successfully');
    } catch (_) {
      Get.snackbar('Error', 'Unable to send part request');
    } finally {
      _setActionLoading('send_part_request', false);
    }
  }

  Future<void> onApprovePartRequestTap() async {
    if (isActionInProgress) {
      return;
    }
    if (jobCard.recordId.trim().isEmpty) {
      Get.snackbar('Error', 'Job card record was not found');
      return;
    }
    try {
      _setActionLoading('approve_part_request', true);
      await _jobCardService.updatePartRequestStatus(
        jobCard.recordId,
        JobCardPartRequestStatus.approved,
      );
      _rebuildLocalJobCard(
        partRequestStatus: JobCardPartRequestStatus.approved,
      );
      update();
      Get.snackbar('Approved', 'Part request approved successfully');
    } catch (_) {
      Get.snackbar('Error', 'Unable to approve part request');
    } finally {
      _setActionLoading('approve_part_request', false);
    }
  }

  @override
  void onClose() {
    _diagnosisTimer?.cancel();
    scrollController.dispose();
    noteTextController.dispose();
    suggestedRepairController.dispose();
    recommendationReasonController.dispose();
    laborCostController.dispose();
    partsCostController.dispose();
    partNameController.dispose();
    partCodeController.dispose();
    quantityRequiredController.dispose();
    partPriceController.dispose();
    super.onClose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) {
        return;
      }
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> onStartDiagnosisTap() async {
    if (isActionInProgress) {
      return;
    }
    if (isDiagnosisRunning) {
      _stopDiagnosisTimer();
    } else {
      await _updateStatus(
        JobCardStatus.diagnosisStarted,
        successTitle: 'Started',
        successMessage: 'Diagnosis started',
      );
      _startDiagnosisTimer();
    }
    update();
  }

  Future<void> onStartRepairTap() async {
    if (isActionInProgress) {
      return;
    }
    if (isRepairRunning) {
      _stopRepairTimer();
    } else {
      await _updateStatus(
        JobCardStatus.workInProgress,
        successTitle: 'Started',
        successMessage: 'Repair started',
      );
      _startRepairTimer();
    }
    update();
  }

  void _hydrateSuggestedRepairDraft() {
    suggestedRepairController.text = details.workDetails.serviceName.trim();
    recommendationReasonController.text = details.suggestedRepairReason.trim();
    laborCostController.text = _extractCostValue('Labor cost');
    partsCostController.text = _extractCostValue('Parts Cost');
    partNameController.text = _extractInfoValue('Part name');
    partCodeController.text = _extractInfoValue('Part code');
    quantityRequiredController.text = _extractInfoValue('Quantity Required');
    partPriceController.text = _extractInfoValue('Price');
  }

  String _extractInfoValue(String label) {
    for (final DetailInfoRow item in details.partsInfo) {
      if (item.label.toLowerCase() == label.toLowerCase()) {
        return _cleanStoredValue(item.value);
      }
    }
    return '';
  }

  String _extractCostValue(String label) {
    for (final CostInfoRow item in details.estimatedCost) {
      if (item.label.toLowerCase() == label.toLowerCase()) {
        return _cleanStoredValue(item.value);
      }
    }
    return '';
  }

  String _cleanStoredValue(String value) {
    final String trimmed = value.trim();
    if (trimmed == AppConstants.noInformationYet.tr) {
      return '';
    }
    return trimmed.replaceAll(RegExp(r'[^0-9A-Za-z .,\-]'), '').trim();
  }

  Future<bool> _persistSuggestedRepairDraft({
    required String successTitle,
    required String successMessage,
    bool showToast = true,
    bool requireEstimatedCost = false,
  }) async {
    final String suggestedRepair = suggestedRepairController.text.trim();
    final String recommendationReason =
        recommendationReasonController.text.trim();
    final String laborCost = laborCostController.text.trim();
    final String partsCost = partsCostController.text.trim();
    final String partName = partNameController.text.trim();
    final String partCode = partCodeController.text.trim();
    final String quantityRequired = quantityRequiredController.text.trim();
    final String partPrice = partPriceController.text.trim();

    if (suggestedRepair.isEmpty) {
      Get.snackbar('Missing repair', 'Add a suggested repair before continuing');
      return false;
    }
    if (recommendationReason.isEmpty) {
      Get.snackbar(
        'Missing reason',
        'Explain why this repair is being recommended',
      );
      return false;
    }
    if (requireEstimatedCost &&
        _parseAmount(laborCost) + _parseAmount(partsCost) <= 0) {
      Get.snackbar(
        'Missing estimate',
        'Add labor cost or parts cost before sending for approval',
      );
      return false;
    }
    if (partName.isNotEmpty &&
        quantityRequired.isEmpty &&
        _parseAmount(partPrice) <= 0) {
      Get.snackbar(
        'Incomplete part info',
        'Add quantity or price for the listed part before continuing',
      );
      return false;
    }

    try {
      isSavingSuggestedRepair = true;
      update();
      if (jobCard.recordId.trim().isNotEmpty) {
        await _jobCardService.updateSuggestedRepair(
          jobCard.recordId,
          recommendedService: suggestedRepair,
          recommendationReason: recommendationReason,
          laborCost: laborCost,
          partsCost: partsCost,
          partName: partName,
          partCode: partCode,
          quantityRequired: quantityRequired,
          partPrice: partPrice,
        );
      }
      _rebuildLocalJobCard();
      if (showToast) {
        Get.snackbar(successTitle, successMessage);
      }
      return true;
    } catch (_) {
      Get.snackbar('Error', 'Unable to save suggested repair');
      return false;
    } finally {
      isSavingSuggestedRepair = false;
      update();
    }
  }

  void _rebuildLocalJobCard({
    JobCardPartRequestStatus? partRequestStatus,
  }) {
    final WorkRequestedDetails updatedWorkDetails = WorkRequestedDetails(
      serviceType: details.workDetails.serviceType,
      serviceName: _valueOrFallback(suggestedRepairController.text),
      complaint: details.workDetails.complaint,
      imageCount: details.workDetails.imageCount,
      imageUrls: details.workDetails.imageUrls,
    );

    details = JobCardDetailsData(
      headingStatus: currentStatus.label,
      elapsedTime: elapsedTimeLabel,
      progressLabel: currentStatus.progressLabel,
      progressValue: currentStatus.progressValue,
      suggestedRepairReason: recommendationReasonController.text.trim(),
      customerInfo: details.customerInfo,
      vehicleInfo: details.vehicleInfo,
      workDetails: updatedWorkDetails,
      notes: List<JobCardNote>.from(savedNotes),
      timeline: details.timeline,
      partsInfo: <DetailInfoRow>[
        DetailInfoRow(
          label: 'Part code',
          value: _valueOrFallback(partCodeController.text),
        ),
        DetailInfoRow(
          label: 'Part name',
          value: _valueOrFallback(partNameController.text),
        ),
        DetailInfoRow(
          label: 'Quantity Required',
          value: _valueOrFallback(quantityRequiredController.text),
        ),
        DetailInfoRow(
          label: 'Price',
          value: _formatCurrency(_parseAmount(partPriceController.text)),
        ),
      ],
      estimatedCost: <CostInfoRow>[
        CostInfoRow(
          label: 'Labor cost',
          value: _formatCurrency(_parseAmount(laborCostController.text)),
        ),
        CostInfoRow(
          label: 'Parts Cost',
          value: _formatCurrency(_parseAmount(partsCostController.text)),
        ),
        const CostInfoRow(label: 'GST', value: '18 %'),
        CostInfoRow(
          label: 'Total',
          value: _formatCurrency(
            _parseAmount(laborCostController.text) +
                _parseAmount(partsCostController.text),
          ),
          isHighlighted: true,
        ),
      ],
    );

    jobCard = JobCard(
      recordId: jobCard.recordId,
      jobId: jobCard.jobId,
      status: currentStatus,
      customerName: jobCard.customerName,
      vehicleNumber: jobCard.vehicleNumber,
      price: _formatCurrency(
        _parseAmount(laborCostController.text) + _parseAmount(partsCostController.text),
      ),
      date: jobCard.date,
      imageUrl: jobCard.imageUrl,
      details: details,
      partRequestStatus: partRequestStatus ?? jobCard.partRequestStatus,
    );
  }

  void _startDiagnosisTimer() {
    isDiagnosisRunning = true;
    _diagnosisTimer?.cancel();
    _diagnosisTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      diagnosisElapsed += const Duration(seconds: 1);
      update();
    });
  }

  void _stopDiagnosisTimer() {
    isDiagnosisRunning = false;
    _diagnosisTimer?.cancel();
    _diagnosisTimer = null;
  }

  void _startRepairTimer() {
    isRepairRunning = true;
    _diagnosisTimer?.cancel();
    _diagnosisTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      diagnosisElapsed += const Duration(seconds: 1);
      update();
    });
  }

  void _stopRepairTimer() {
    isRepairRunning = false;
    _diagnosisTimer?.cancel();
    _diagnosisTimer = null;
  }

  Duration _parseElapsed(String value) {
    final List<String> parts = value.split(':');
    if (parts.length != 3) {
      return Duration.zero;
    }
    final int hours = int.tryParse(parts[0].trim()) ?? 0;
    final int minutes = int.tryParse(parts[1].trim()) ?? 0;
    final int seconds = int.tryParse(parts[2].trim()) ?? 0;
    return Duration(hours: hours, minutes: minutes, seconds: seconds);
  }

  String _formatDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    final String hh = hours.toString().padLeft(2, '0');
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$hh : $mm : $ss';
  }

  int _parseAmount(String value) {
    final String cleaned = value.replaceAll(RegExp('[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  String _formatCurrency(int amount) {
    if (amount <= 0) {
      return AppConstants.noInformationYet.tr;
    }
    return '${AppConstants.currencySymbol.tr} $amount';
  }

  String _valueOrFallback(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? AppConstants.noInformationYet.tr : trimmed;
  }

  Future<void> _updateStatus(
    JobCardStatus nextStatus, {
    required String successTitle,
    required String successMessage,
    bool showToast = true,
  }) async {
    if (currentStatus == nextStatus || isActionInProgress) {
      return;
    }
    try {
      _setActionLoading(nextStatus.value, true);
      if (jobCard.recordId.trim().isNotEmpty) {
        await _jobCardService.updateJobCardStatus(jobCard.recordId, nextStatus);
      }
      currentStatus = nextStatus;
      isDiagnosisRunning = currentStatus == JobCardStatus.diagnosisStarted;
      isRepairRunning = currentStatus == JobCardStatus.workInProgress;
      _rebuildLocalJobCard();
      update();
      if (showToast) {
        Get.snackbar(successTitle, successMessage);
      }
    } catch (_) {
      Get.snackbar('Error', 'Unable to update job card status');
    } finally {
      _setActionLoading(nextStatus.value, false);
    }
  }

  bool isActionLoading(String actionKey) =>
      isActionInProgress && activeActionKey == actionKey;

  void _setActionLoading(String actionKey, bool isLoading) {
    isActionInProgress = isLoading;
    activeActionKey = isLoading ? actionKey : '';
    update();
  }
}
