import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:image_picker/image_picker.dart';

class JobCardDetailsController extends GetxController {
  late final JobCard jobCard;
  late final JobCardDetailsData details;
  final ScrollController scrollController = ScrollController();
  final TextEditingController noteTextController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final JobCardService _jobCardService = JobCardService();
  late final List<JobCardNote> savedNotes;
  late JobCardStatus currentStatus;
  String? selectedVehicleImagePath;
  bool isCustomerView = false;
  bool showDeclineReasons = false;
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
    } else {
      throw ArgumentError('JobCardDetailsScreen requires a JobCard argument');
    }
    details = jobCard.details;
    currentStatus = jobCard.status;
    isDiagnosisRunning = currentStatus == JobCardStatus.diagnosisStarted;
    isRepairRunning = currentStatus == JobCardStatus.workInProgress;
    diagnosisElapsed = _parseElapsed(details.elapsedTime);
    savedNotes = List<JobCardNote>.from(details.notes);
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
      !isCustomerView && currentStatus.canMechanicManageDiagnosis;

  bool get showRepairAction =>
      !isCustomerView && currentStatus.canMechanicManageRepair;

  bool get showSendForApprovalAction =>
      !isCustomerView && currentStatus == JobCardStatus.diagnosisStarted;

  bool get showSendForTestingAction =>
      !isCustomerView && currentStatus == JobCardStatus.workInProgress;

  bool get showCompleteTestingAction =>
      !isCustomerView && currentStatus == JobCardStatus.testing;

  bool get showBottomMechanicPrimaryAction =>
      !isCustomerView && currentStatus != JobCardStatus.completed;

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
    Get.snackbar(
      AppConstants.downloadInvoiceText.tr,
      AppConstants.downloadPreparingText.tr,
    );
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
    update();
    Get.back();
    Get.snackbar('Saved', 'Note saved successfully');
  }

  @override
  void onClose() {
    _diagnosisTimer?.cancel();
    scrollController.dispose();
    noteTextController.dispose();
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

  Future<void> onSendForApprovalTap() async {
    _stopDiagnosisTimer();
    await _updateStatus(
      JobCardStatus.sentForApproval,
      successTitle: 'Sent',
      successMessage: 'Job card sent for approval',
    );
  }

  Future<void> onSendForTestingTap() async {
    _stopRepairTimer();
    await _updateStatus(
      JobCardStatus.testing,
      successTitle: 'Sent',
      successMessage: 'Job card sent for testing',
    );
  }

  Future<void> onCompleteTestingTap() async {
    await _updateStatus(
      JobCardStatus.completed,
      successTitle: 'Completed',
      successMessage: 'Testing completed successfully',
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

  Future<void> _updateStatus(
    JobCardStatus nextStatus, {
    required String successTitle,
    required String successMessage,
    bool showToast = true,
  }) async {
    if (currentStatus == nextStatus) {
      return;
    }
    try {
      if (jobCard.recordId.trim().isNotEmpty) {
        await _jobCardService.updateJobCardStatus(jobCard.recordId, nextStatus);
      }
      currentStatus = nextStatus;
      isDiagnosisRunning = currentStatus == JobCardStatus.diagnosisStarted;
      isRepairRunning = currentStatus == JobCardStatus.workInProgress;
      update();
      if (showToast) {
        Get.snackbar(successTitle, successMessage);
      }
    } catch (_) {
      Get.snackbar('Error', 'Unable to update job card status');
    }
  }
}
