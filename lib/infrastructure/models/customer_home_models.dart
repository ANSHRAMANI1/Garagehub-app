import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';

class CustomerVehicleCard {
  final JobCardCreationModel jobCard;
  final String jobId;
  final String status;
  final String vehicleNumber;
  final String vehicleModel;
  final String fuelType;
  final int currentStageIndex;

  CustomerVehicleCard({
    required this.jobCard,
    required this.jobId,
    required this.status,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.fuelType,
    required this.currentStageIndex,
  });
}

class SuggestedRepairCard {
  final JobCardCreationModel jobCard;
  final String jobId;
  final String status;
  final String title;
  final String description;
  final bool isApprovalRequired;

  SuggestedRepairCard({
    required this.jobCard,
    required this.jobId,
    required this.status,
    required this.title,
    required this.description,
    required this.isApprovalRequired,
  });
}

class VehicleHistoryEntry {
  final String jobId;
  final String status;
  final String vehicleNumber;
  final String vehicleModel;
  final String fuelType;
  final String garageName;
  final String date;

  VehicleHistoryEntry({
    required this.jobId,
    required this.status,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.fuelType,
    required this.garageName,
    required this.date,
  });
}
