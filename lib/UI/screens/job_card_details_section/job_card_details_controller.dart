import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_models.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:image_picker/image_picker.dart';

class JobCardDetailsController extends GetxController {
  late final JobCard jobCard;
  late final JobCardDetailsData details;
  final TextEditingController noteTextController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  late final List<JobCardNote> savedNotes;
  String? selectedVehicleImagePath;
  bool isCustomerView = false;
  bool showDeclineReasons = false;
  final Set<String> selectedDeclineReasons = <String>{};
  bool isDiagnosisRunning = false;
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
    diagnosisElapsed = _parseElapsed(details.elapsedTime);
    savedNotes = List<JobCardNote>.from(details.notes);
  }

  void onStatusTimelineTap() {
    Get.toNamed(RoutesConstants.statusTimelineScreen, arguments: jobCard);
  }

  String get elapsedTimeLabel => _formatDuration(diagnosisElapsed);

  bool get isPendingStatus {
    return jobCard.status.trim().toLowerCase() ==
        AppConstants.pendingStatusText.tr.toLowerCase();
  }

  bool get isCompletedStatus {
    return jobCard.status.trim().toLowerCase() ==
        AppConstants.completedStatusText.tr.toLowerCase();
  }

  void onCustomerApprove() {}

  void onCustomerDecline() {}

  void onDownloadInvoice() {}

  void toggleDeclineReasons() {
    showDeclineReasons = !showDeclineReasons;
    update();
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

  void onSaveNoteTap() {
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
    update();
    Get.back();
    Get.snackbar('Saved', 'Note saved successfully');
  }

  @override
  void onClose() {
    _diagnosisTimer?.cancel();
    noteTextController.dispose();
    super.onClose();
  }

  void onStartDiagnosisTap() {
    if (isDiagnosisRunning) {
      _stopDiagnosisTimer();
    } else {
      _startDiagnosisTimer();
    }
    update();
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
}
