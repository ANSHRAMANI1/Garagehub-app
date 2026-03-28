import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:garage_hub/firebase_options.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:garage_hub/infrastructure/services/job_card_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:home_widget/home_widget.dart';

const String _widgetModeKey = 'gh_widget_mode';
const String _widgetTitleKey = 'gh_widget_title';
const String _widgetSubtitleKey = 'gh_widget_subtitle';
const String _widgetNoticeKey = 'gh_widget_notice';
const String _widgetJobsJsonKey = 'gh_widget_jobs_json';
const String _widgetExpandedJobIdKey = 'gh_widget_expanded_job_id';
const String _widgetContentHashKey = 'gh_widget_content_hash';
const String _widgetLastActionSignatureKey = 'gh_widget_last_action_signature';
const String _widgetLastActionAtKey = 'gh_widget_last_action_at';

enum _WidgetMode { notLoggedIn, nonMechanic, mechanic }

class AndroidHomeWidgetService {
  AndroidHomeWidgetService._();

  static const String providerName = 'GarageHubMechanicWidgetProvider';
  static const String qualifiedProviderName =
      'com.garagehub.app.garage_hub.GarageHubMechanicWidgetProvider';
  static const int maxJobs = 10;
  static const int _duplicateActionWindowMs = 1500;

  static Future<void> initialize() async {
    if (!Platform.isAndroid) {
      return;
    }
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await HomeWidget.registerInteractivityCallback(garageHubWidgetCallback);
    } catch (error) {
      log('Android widget registration failed: $error');
    }
  }

  static Future<void> syncMechanicWidget({String? notice}) async {
    if (kIsWeb) {
      return;
    }
    if (!Platform.isAndroid) {
      return;
    }

    try {
      await SharedPreferenceService.getInstance();

      final bool isLoggedIn = await SharedPreferenceService.getLoggedIn;
      if (!isLoggedIn) {
        final String normalizedNotice = _normalizeNotice(notice);
        await _saveWidgetMode(
          mode: _WidgetMode.notLoggedIn,
          title: 'Garage Hub',
          subtitle: 'Not logged in',
          notice: normalizedNotice,
        );
        await _clearJobSlots();
        await _updateWidgetIfChanged(await _buildStoredWidgetContentHash());
        return;
      }

      final String rawRole = await _resolveCurrentRole();
      final String normalizedRole = _normalizeRole(rawRole);
      if (normalizedRole != AppConstants.mechanicText.toLowerCase()) {
        final String normalizedNotice = _normalizeNotice(notice);
        await _saveWidgetMode(
          mode: _WidgetMode.nonMechanic,
          title: 'Garage Hub',
          subtitle: 'Mechanic widget',
          notice: normalizedNotice,
        );
        await _clearJobSlots();
        await _updateWidgetIfChanged(await _buildStoredWidgetContentHash());
        return;
      }

      await _ensureFirebaseInitialized();

      final String email = (await SharedPreferenceService.getUserDetail ?? '')
          .trim()
          .toLowerCase();
      final List<JobCardCreationModel> allJobs = await JobCardService()
          .fetchJobCards();
      final List<JobCardCreationModel> assignedJobs = allJobs
          .where(
            (JobCardCreationModel model) =>
                model.employeeId.trim().toLowerCase() == email,
          )
          .take(maxJobs)
          .toList();

      String expandedJobId =
          await HomeWidget.getWidgetData<String>(_widgetExpandedJobIdKey) ?? '';
      if (expandedJobId.isNotEmpty &&
          !assignedJobs.any(
            (JobCardCreationModel model) => model.id == expandedJobId,
          )) {
        expandedJobId = '';
      }

      final String subtitle = assignedJobs.isEmpty
          ? 'No assigned jobs'
          : '${assignedJobs.length} assigned job${assignedJobs.length == 1 ? '' : 's'}';
      final String normalizedNotice = _normalizeNotice(notice);
      await _saveWidgetMode(
        mode: _WidgetMode.mechanic,
        title: 'Mechanic Jobs',
        subtitle: subtitle,
        notice: normalizedNotice,
      );
      await HomeWidget.saveWidgetData<String>(
        _widgetJobsJsonKey,
        _encodeJobsJson(assignedJobs),
      );
      await HomeWidget.saveWidgetData<String>(
        _widgetExpandedJobIdKey,
        expandedJobId.isEmpty ? null : expandedJobId,
      );

      for (int index = 0; index < maxJobs; index++) {
        final JobCardCreationModel? job = index < assignedJobs.length
            ? assignedJobs[index]
            : null;
        await _saveJobSlot(index, job, expandedJobId: expandedJobId);
      }

      await _updateWidgetIfChanged(await _buildStoredWidgetContentHash());
    } catch (error, stackTrace) {
      log('Android widget sync failed: $error');
      log(stackTrace.toString());
      final String existingHash =
          await HomeWidget.getWidgetData<String>(_widgetContentHashKey) ?? '';
      if (existingHash.isNotEmpty) {
        return;
      }
      await _saveWidgetMode(
        mode: _WidgetMode.mechanic,
        title: 'Mechanic Jobs',
        subtitle: 'Unable to refresh widget',
        notice: 'Open the app to refresh widget data.',
      );
      await HomeWidget.saveWidgetData<String>(_widgetJobsJsonKey, '[]');
      await _clearJobSlots();
      await _updateWidgetIfChanged(await _buildStoredWidgetContentHash());
    }
  }

  static Future<void> handleWidgetAction(Uri? uri) async {
    if (!Platform.isAndroid || uri == null) {
      return;
    }

    WidgetsFlutterBinding.ensureInitialized();
    await SharedPreferenceService.getInstance();
    await _ensureFirebaseInitialized();

    if (await _isDuplicateWidgetAction(uri)) {
      return;
    }

    final String host = uri.host.trim().toLowerCase();
    if (host == 'refresh') {
      await syncMechanicWidget();
      return;
    }

    if (host == 'expand') {
      final String jobId = uri.queryParameters['jobId']?.trim() ?? '';
      await _toggleExpandedJob(jobId);
      return;
    }

    if (host != 'action') {
      return;
    }

    final String jobId = uri.queryParameters['jobId']?.trim() ?? '';
    final String actionType = uri.queryParameters['type']?.trim() ?? '';
    if (jobId.isEmpty || actionType.isEmpty) {
      await syncMechanicWidget(notice: 'Invalid widget action.');
      return;
    }

    final JobCardService jobCardService = JobCardService();
    final JobCardCreationModel? job = await jobCardService.fetchJobCardById(
      jobId,
    );
    if (job == null) {
      await syncMechanicWidget(notice: 'Job card no longer exists.');
      return;
    }

    try {
      switch (actionType) {
        case 'start_diagnosis':
          if (job.statusEnum != JobCardStatus.diagnosisStarted) {
            await jobCardService.updateJobCardStatus(
              jobId,
              JobCardStatus.diagnosisStarted,
            );
          }
          await _setDiagnosisRunning(jobId, true);
          await syncMechanicWidget();
          return;
        case 'stop_diagnosis':
          await _setDiagnosisRunning(jobId, false);
          await syncMechanicWidget();
          return;
        case 'start_repair':
          if (job.statusEnum != JobCardStatus.workInProgress) {
            await jobCardService.updateJobCardStatus(
              jobId,
              JobCardStatus.workInProgress,
            );
          }
          await _setRepairRunning(jobId, true);
          await syncMechanicWidget();
          return;
        case 'stop_repair':
          await _setRepairRunning(jobId, false);
          await syncMechanicWidget();
          return;
        case 'send_for_approval':
          if (!_canSendForApproval(job)) {
            await syncMechanicWidget(
              notice: 'Open the app and add estimate details first.',
            );
            return;
          }
          await _setDiagnosisRunning(jobId, false);
          await jobCardService.updateJobCardStatus(
            jobId,
            JobCardStatus.sentForApproval,
          );
          await syncMechanicWidget();
          return;
        case 'send_part_request':
          if (!_hasPartRequestData(job)) {
            await syncMechanicWidget(
              notice: 'Open the app and add part details first.',
            );
            return;
          }
          await jobCardService.updatePartRequestStatus(
            jobId,
            JobCardPartRequestStatus.requested,
          );
          await syncMechanicWidget();
          return;
        case 'send_for_testing':
          await _setRepairRunning(jobId, false);
          await jobCardService.updateJobCardStatus(
            jobId,
            JobCardStatus.testing,
          );
          await syncMechanicWidget();
          return;
        case 'complete_testing':
          await _setRepairRunning(jobId, false);
          await jobCardService.updateJobCardStatus(
            jobId,
            JobCardStatus.completed,
          );
          await syncMechanicWidget();
          return;
        default:
          await syncMechanicWidget(notice: 'Unsupported widget action.');
          return;
      }
    } catch (error, stackTrace) {
      log('Android widget action failed: $error');
      log(stackTrace.toString());
      await syncMechanicWidget(notice: 'Unable to update job from widget.');
    }
  }

  static Future<void> _saveWidgetMode({
    required _WidgetMode mode,
    required String title,
    required String subtitle,
    String? notice,
  }) async {
    await HomeWidget.saveWidgetData<String>(_widgetModeKey, mode.name);
    await HomeWidget.saveWidgetData<String>(_widgetTitleKey, title);
    await HomeWidget.saveWidgetData<String>(_widgetSubtitleKey, subtitle);
    await HomeWidget.saveWidgetData<String>(
      _widgetNoticeKey,
      notice == null || notice.trim().isEmpty ? null : notice.trim(),
    );
    if (mode != _WidgetMode.mechanic) {
      await HomeWidget.saveWidgetData<String>(_widgetJobsJsonKey, '[]');
    }
  }

  static Future<void> _saveJobSlot(
    int index,
    JobCardCreationModel? job, {
    required String expandedJobId,
  }) async {
    final String prefix = 'gh_widget_job_$index';
    if (job == null) {
      await _clearJobSlot(prefix);
      return;
    }

    await _normalizeRunningFlags(job);
    final List<_WidgetAction> actions = await _buildActions(job);
    await HomeWidget.saveWidgetData<String>('${prefix}_id', job.id);
    await HomeWidget.saveWidgetData<String>(
      '${prefix}_summary',
      _buildSummary(job),
    );
    await HomeWidget.saveWidgetData<String>(
      '${prefix}_status',
      job.statusEnum.label,
    );
    await HomeWidget.saveWidgetData<bool>(
      '${prefix}_expanded',
      job.id == expandedJobId,
    );

    for (int actionIndex = 0; actionIndex < 3; actionIndex++) {
      final _WidgetAction? action = actionIndex < actions.length
          ? actions[actionIndex]
          : null;
      await HomeWidget.saveWidgetData<String>(
        '${prefix}_action_${actionIndex}_label',
        action?.label,
      );
      await HomeWidget.saveWidgetData<String>(
        '${prefix}_action_${actionIndex}_type',
        action?.type,
      );
    }
  }

  static Future<void> _clearJobSlots() async {
    for (int index = 0; index < maxJobs; index++) {
      await _clearJobSlot('gh_widget_job_$index');
    }
  }

  static Future<void> _clearJobSlot(String prefix) async {
    await HomeWidget.saveWidgetData<String>('${prefix}_id', null);
    await HomeWidget.saveWidgetData<String>('${prefix}_summary', null);
    await HomeWidget.saveWidgetData<String>('${prefix}_status', null);
    await HomeWidget.saveWidgetData<bool>('${prefix}_expanded', null);
    for (int actionIndex = 0; actionIndex < 3; actionIndex++) {
      await HomeWidget.saveWidgetData<String>(
        '${prefix}_action_${actionIndex}_label',
        null,
      );
      await HomeWidget.saveWidgetData<String>(
        '${prefix}_action_${actionIndex}_type',
        null,
      );
    }
  }

  static Future<List<_WidgetAction>> _buildActions(
    JobCardCreationModel job,
  ) async {
    final JobCardStatus status = job.statusEnum;
    final List<_WidgetAction> actions = <_WidgetAction>[];

    if (status == JobCardStatus.jobCardCreated) {
      actions.add(const _WidgetAction('Start Diagnosis', 'start_diagnosis'));
    }

    if (status == JobCardStatus.diagnosisStarted) {
      final bool isRunning = await _isDiagnosisRunning(job.id);
      actions.add(
        _WidgetAction(
          isRunning ? 'Stop Diagnosis' : 'Start Diagnosis',
          isRunning ? 'stop_diagnosis' : 'start_diagnosis',
        ),
      );
      actions.add(const _WidgetAction('Send Approval', 'send_for_approval'));
    }

    if (status == JobCardStatus.estimateApproved) {
      actions.add(const _WidgetAction('Start Repair', 'start_repair'));
    }

    switch (status) {
      case JobCardStatus.estimationDeclined:
        actions.add(const _WidgetAction('Send Approval', 'send_for_approval'));
        actions.add(const _WidgetAction('Start Diagnosis', 'start_diagnosis'));
        break;
      case JobCardStatus.estimateApproved:
        if (job.partRequestStatusEnum == JobCardPartRequestStatus.none) {
          actions.add(
            const _WidgetAction('Send Part Request', 'send_part_request'),
          );
        }
        break;
      case JobCardStatus.workInProgress:
        final bool isRunning = await _isRepairRunning(job.id);
        actions.add(
          _WidgetAction(
            isRunning ? 'Stop Repairing' : 'Start Repairing',
            isRunning ? 'stop_repair' : 'start_repair',
          ),
        );
        actions.add(const _WidgetAction('Send Testing', 'send_for_testing'));
        break;
      case JobCardStatus.testing:
        actions.add(const _WidgetAction('Complete', 'complete_testing'));
        break;
      case JobCardStatus.jobCardCreated:
      case JobCardStatus.diagnosisStarted:
      case JobCardStatus.sentForApproval:
      case JobCardStatus.completed:
        break;
    }

    return actions.take(3).toList();
  }

  static bool _canSendForApproval(JobCardCreationModel job) {
    return job.recommendedService.trim().isNotEmpty &&
        (job.laborCost.trim().isNotEmpty || job.partsCost.trim().isNotEmpty);
  }

  static bool _hasPartRequestData(JobCardCreationModel job) {
    return job.partName.trim().isNotEmpty &&
        job.quantityRequired.trim().isNotEmpty;
  }

  static String _buildSummary(JobCardCreationModel job) {
    final String jobId = job.jobCardNumber.isNotEmpty
        ? job.jobCardNumber
        : job.id;
    final String customer = job.customerName.trim().isEmpty
        ? 'Unknown customer'
        : job.customerName.trim();
    final String vehicle = job.vehicleNumber.trim().isEmpty
        ? 'No vehicle'
        : job.vehicleNumber.trim();
    return '$jobId  •  $customer  •  $vehicle';
  }

  static String _encodeJobsJson(List<JobCardCreationModel> jobs) {
    return jsonEncode(
      jobs
          .take(maxJobs)
          .map(
            (JobCardCreationModel job) => <String, dynamic>{
              'id': job.id,
              'jobCardNumber': job.jobCardNumber.trim().isEmpty
                  ? job.id
                  : job.jobCardNumber.trim(),
              'customerName': job.customerName.trim().isEmpty
                  ? 'Unknown customer'
                  : job.customerName.trim(),
              'vehicleNumber': job.vehicleNumber.trim().isEmpty
                  ? 'No vehicle'
                  : job.vehicleNumber.trim(),
              'status': job.statusEnum.label,
              'complaint': job.customerComplaint.trim(),
            },
          )
          .toList(),
    );
  }

  static String _normalizeRole(String role) {
    final String trimmed = role.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return trimmed.replaceAll(RegExp(r'''^['"]|['"]$'''), '').toLowerCase();
  }

  static String _normalizeNotice(String? notice) {
    final String normalized = notice?.trim() ?? '';
    if (normalized.isEmpty) {
      return '';
    }
    if (normalized.toLowerCase() == 'widget refreshed.') {
      return '';
    }
    return normalized;
  }

  static String _diagnosisRunningKey(String jobId) =>
      'gh_widget_diag_running_$jobId';

  static String _repairRunningKey(String jobId) =>
      'gh_widget_repair_running_$jobId';

  static Future<bool> _isDiagnosisRunning(String jobId) async {
    return await HomeWidget.getWidgetData<bool>(_diagnosisRunningKey(jobId)) ??
        true;
  }

  static Future<bool> _isRepairRunning(String jobId) async {
    return await HomeWidget.getWidgetData<bool>(_repairRunningKey(jobId)) ??
        true;
  }

  static Future<void> _setDiagnosisRunning(String jobId, bool isRunning) async {
    await HomeWidget.saveWidgetData<bool>(
      _diagnosisRunningKey(jobId),
      isRunning,
    );
  }

  static Future<void> _setRepairRunning(String jobId, bool isRunning) async {
    await HomeWidget.saveWidgetData<bool>(_repairRunningKey(jobId), isRunning);
  }

  static Future<void> _normalizeRunningFlags(JobCardCreationModel job) async {
    if (job.statusEnum != JobCardStatus.diagnosisStarted) {
      await HomeWidget.saveWidgetData<bool>(_diagnosisRunningKey(job.id), null);
    }
    if (job.statusEnum != JobCardStatus.workInProgress) {
      await HomeWidget.saveWidgetData<bool>(_repairRunningKey(job.id), null);
    }
  }

  static Future<bool> _isDuplicateWidgetAction(Uri uri) async {
    final String signature = uri.toString();
    final int now = DateTime.now().millisecondsSinceEpoch;
    final String lastSignature =
        await HomeWidget.getWidgetData<String>(_widgetLastActionSignatureKey) ??
        '';
    final int lastAt =
        await HomeWidget.getWidgetData<int>(_widgetLastActionAtKey) ?? 0;

    await HomeWidget.saveWidgetData<String>(
      _widgetLastActionSignatureKey,
      signature,
    );
    await HomeWidget.saveWidgetData<int>(_widgetLastActionAtKey, now);

    return lastSignature == signature &&
        now - lastAt >= 0 &&
        now - lastAt < _duplicateActionWindowMs;
  }

  static Future<void> _toggleExpandedJob(String jobId) async {
    final String currentExpandedId =
        await HomeWidget.getWidgetData<String>(_widgetExpandedJobIdKey) ?? '';
    final String nextExpandedId = currentExpandedId == jobId ? '' : jobId;

    await HomeWidget.saveWidgetData<String>(
      _widgetExpandedJobIdKey,
      nextExpandedId.isEmpty ? null : nextExpandedId,
    );

    for (int index = 0; index < maxJobs; index++) {
      final String prefix = 'gh_widget_job_$index';
      final String slotJobId =
          await HomeWidget.getWidgetData<String>('${prefix}_id') ?? '';
      await HomeWidget.saveWidgetData<bool>(
        '${prefix}_expanded',
        slotJobId.isNotEmpty && slotJobId == nextExpandedId,
      );
    }

    await _updateWidgetIfChanged(await _buildStoredWidgetContentHash());
  }

  static Future<String> _buildStoredWidgetContentHash() async {
    final String mode =
        await HomeWidget.getWidgetData<String>(_widgetModeKey) ??
        _WidgetMode.notLoggedIn.name;
    final String title =
        await HomeWidget.getWidgetData<String>(_widgetTitleKey) ?? '';
    final String subtitle =
        await HomeWidget.getWidgetData<String>(_widgetSubtitleKey) ?? '';
    final String notice =
        await HomeWidget.getWidgetData<String>(_widgetNoticeKey) ?? '';
    final String jobsJson =
        await HomeWidget.getWidgetData<String>(_widgetJobsJsonKey) ?? '[]';
    final String expandedJobId =
        await HomeWidget.getWidgetData<String>(_widgetExpandedJobIdKey) ?? '';

    final StringBuffer buffer = StringBuffer()
      ..write(mode)
      ..write('|')
      ..write(title)
      ..write('|')
      ..write(subtitle)
      ..write('|')
      ..write(notice)
      ..write('|')
      ..write(jobsJson)
      ..write('|')
      ..write(expandedJobId);

    for (int index = 0; index < maxJobs; index++) {
      final String prefix = 'gh_widget_job_$index';
      final String jobId =
          await HomeWidget.getWidgetData<String>('${prefix}_id') ?? '';
      final String summary =
          await HomeWidget.getWidgetData<String>('${prefix}_summary') ?? '';
      final String status =
          await HomeWidget.getWidgetData<String>('${prefix}_status') ?? '';
      final bool isExpanded =
          await HomeWidget.getWidgetData<bool>('${prefix}_expanded') ?? false;

      buffer
        ..write('|')
        ..write(jobId)
        ..write('|')
        ..write(summary)
        ..write('|')
        ..write(status)
        ..write('|')
        ..write(isExpanded);

      for (int actionIndex = 0; actionIndex < 3; actionIndex++) {
        final String label =
            await HomeWidget.getWidgetData<String>(
              '${prefix}_action_${actionIndex}_label',
            ) ??
            '';
        final String type =
            await HomeWidget.getWidgetData<String>(
              '${prefix}_action_${actionIndex}_type',
            ) ??
            '';
        buffer
          ..write('|')
          ..write(label)
          ..write('|')
          ..write(type);
      }
    }

    return buffer.toString().hashCode.toString();
  }

  static Future<String> _resolveCurrentRole() async {
    final String cachedRole =
        await SharedPreferenceService.getStringValue(
          StorageConstants.userRole,
        ) ??
        '';
    if (cachedRole.trim().isNotEmpty) {
      return cachedRole;
    }

    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return '';
    }

    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
      final String firestoreRole =
          snapshot.data()?['role']?.toString().trim() ?? '';
      if (firestoreRole.isNotEmpty) {
        await SharedPreferenceService.saveStringValue(
          StorageConstants.userRole,
          firestoreRole,
        );
        return firestoreRole;
      }
    } catch (error) {
      log('Android widget role lookup failed: $error');
    }

    return '';
  }

  static Future<void> _ensureFirebaseInitialized() async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }
    await Firebase.initializeApp(
      options: Platform.isAndroid ? DefaultFirebaseOptions.android : null,
    );
  }

  static Future<void> _updateWidgetIfChanged(String nextHash) async {
    final String currentHash =
        await HomeWidget.getWidgetData<String>(_widgetContentHashKey) ?? '';
    if (currentHash == nextHash) {
      return;
    }
    await HomeWidget.saveWidgetData<String>(_widgetContentHashKey, nextHash);
    await HomeWidget.updateWidget(qualifiedAndroidName: qualifiedProviderName);
  }
}

class _WidgetAction {
  const _WidgetAction(this.label, this.type);

  final String label;
  final String type;
}

@pragma('vm:entry-point')
Future<void> garageHubWidgetCallback(Uri? uri) async {
  await AndroidHomeWidgetService.handleWidgetAction(uri);
}
