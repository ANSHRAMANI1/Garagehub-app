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
  final JobCardDetailsData details;
  final JobCardPartRequestStatus partRequestStatus;

  JobCard({
    required this.recordId,
    required this.jobId,
    required this.status,
    required this.customerName,
    required this.vehicleNumber,
    required this.price,
    required this.date,
    required this.imageUrl,
    required this.details,
    this.partRequestStatus = JobCardPartRequestStatus.none,
  });

  String get statusLabel => status.label;
}
