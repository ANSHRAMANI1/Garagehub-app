import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'job_card_details_model.dart';

class JobCard {
  final String recordId;
  final String jobId;
  final JobCardStatus status;
  final String customerName;
  final String vehicleNumber;
  final String price;
  final String date;
  final String imageUrl;
  final int diagnosisDurationSeconds;
  final int repairDurationSeconds;
  final String activeTimerType;
  final DateTime? activeTimerStartedAt;
  final List<String> declineReasons;
  final JobCardDetailsData details;
  final JobCardPartRequestStatus partRequestStatus;
  final String inventoryPartId;
  final int issuedQuantity;
  final int stockAvailableBeforeIssue;
  final int stockAvailableAfterIssue;
  final DateTime? partRequestedAt;
  final DateTime? partApprovedAt;

  JobCard({
    required this.recordId,
    required this.jobId,
    required this.status,
    required this.customerName,
    required this.vehicleNumber,
    required this.price,
    required this.date,
    required this.imageUrl,
    this.diagnosisDurationSeconds = 0,
    this.repairDurationSeconds = 0,
    this.activeTimerType = '',
    this.activeTimerStartedAt,
    this.declineReasons = const <String>[],
    required this.details,
    this.partRequestStatus = JobCardPartRequestStatus.none,
    this.inventoryPartId = '',
    this.issuedQuantity = 0,
    this.stockAvailableBeforeIssue = 0,
    this.stockAvailableAfterIssue = 0,
    this.partRequestedAt,
    this.partApprovedAt,
  });

  String get statusLabel => status.label;
}
