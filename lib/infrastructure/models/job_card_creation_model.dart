import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';

class JobCardCreationModel {
  String id;
  String jobCardNumber;
  String status;
  DateTime? createdAt;
  String createdBy;
  String customerName;
  String email;
  String mobileNumber;
  String address;
  String brandName;
  String vehicleType;
  String vehicleNumber;
  String fuelType;
  String vehicleMake;
  String yearOfManufacture;
  String serviceType;
  String customerComplaint;
  String workRequestedImagePath;
  String workRequestedImageUrl;
  String recommendedService;
  String recommendationReason;
  String laborCost;
  String partsCost;
  String employeeId;
  String mechanicName;
  String assignedDateTime;
  String partName;
  String partCode;
  String quantityRequired;
  String partPrice;
  String partRequestStatus;
  int? orderPriority;
  double? canvasPositionX;
  double? canvasPositionY;
  List<JobCardNote> notes;

  JobCardCreationModel({
    this.id = '',
    this.jobCardNumber = '',
    this.status = 'job_card_created',
    this.createdAt,
    this.createdBy = '',
    this.customerName = '',
    this.email = '',
    this.mobileNumber = '',
    this.address = '',
    this.brandName = '',
    this.vehicleType = '',
    this.vehicleNumber = '',
    this.fuelType = '',
    this.vehicleMake = '',
    this.yearOfManufacture = '',
    this.serviceType = '',
    this.customerComplaint = '',
    this.workRequestedImagePath = '',
    this.workRequestedImageUrl = '',
    this.recommendedService = '',
    this.recommendationReason = '',
    this.laborCost = '',
    this.partsCost = '',
    this.employeeId = '',
    this.mechanicName = '',
    this.assignedDateTime = '',
    this.partName = '',
    this.partCode = '',
    this.quantityRequired = '',
    this.partPrice = '',
    this.partRequestStatus = 'none',
    this.orderPriority,
    this.canvasPositionX,
    this.canvasPositionY,
    this.notes = const <JobCardNote>[],
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'jobCardNumber': jobCardNumber,
      'status': status,
      'createdAt': createdAt,
      'createdBy': createdBy,
      'customerName': customerName,
      'email': email,
      'mobileNumber': mobileNumber,
      'address': address,
      'brandName': brandName,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'fuelType': fuelType,
      'vehicleMake': vehicleMake,
      'yearOfManufacture': yearOfManufacture,
      'serviceType': serviceType,
      'customerComplaint': customerComplaint,
      'workRequestedImageUrl': workRequestedImageUrl,
      'recommendedService': recommendedService,
      'recommendationReason': recommendationReason,
      'laborCost': laborCost,
      'partsCost': partsCost,
      'employeeId': employeeId,
      'mechanicName': mechanicName,
      'assignedDateTime': assignedDateTime,
      'partName': partName,
      'partCode': partCode,
      'quantityRequired': quantityRequired,
      'partPrice': partPrice,
      'partRequestStatus': partRequestStatus,
      if (orderPriority != null) 'orderPriority': orderPriority,
      if (canvasPositionX != null) 'canvasPositionX': canvasPositionX,
      if (canvasPositionY != null) 'canvasPositionY': canvasPositionY,
      'notes': notes.map((JobCardNote note) => note.toJson()).toList(),
    };
  }

  JobCardStatus get statusEnum => JobCardStatusX.fromValue(status);

  set statusEnum(JobCardStatus value) {
    status = value.value;
  }

  JobCardPartRequestStatus get partRequestStatusEnum =>
      JobCardPartRequestStatusX.fromValue(partRequestStatus);

  set partRequestStatusEnum(JobCardPartRequestStatus value) {
    partRequestStatus = value.value;
  }

  factory JobCardCreationModel.fromJson(
    Map<String, dynamic> json, {
    String id = '',
  }) {
    DateTime? createdAt;
    final dynamic createdAtRaw = json['createdAt'];
    if (createdAtRaw is Timestamp) {
      createdAt = createdAtRaw.toDate();
    } else if (createdAtRaw is DateTime) {
      createdAt = createdAtRaw;
    } else if (createdAtRaw != null &&
        createdAtRaw is Map &&
        createdAtRaw['seconds'] != null) {
      final int seconds = createdAtRaw['seconds'] as int;
      createdAt = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    }

    return JobCardCreationModel(
      id: id,
      jobCardNumber: json['jobCardNumber']?.toString() ?? '',
      status: json['status']?.toString() ?? JobCardStatus.jobCardCreated.value,
      createdAt: createdAt,
      createdBy: json['createdBy']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobileNumber: json['mobileNumber']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      brandName: json['brandName']?.toString() ?? '',
      vehicleType: json['vehicleType']?.toString() ?? '',
      vehicleNumber: json['vehicleNumber']?.toString() ?? '',
      fuelType: json['fuelType']?.toString() ?? '',
      vehicleMake: json['vehicleMake']?.toString() ?? '',
      yearOfManufacture: json['yearOfManufacture']?.toString() ?? '',
      serviceType: json['serviceType']?.toString() ?? '',
      customerComplaint: json['customerComplaint']?.toString() ?? '',
      workRequestedImageUrl: json['workRequestedImageUrl']?.toString() ?? '',
      recommendedService: json['recommendedService']?.toString() ?? '',
      recommendationReason: json['recommendationReason']?.toString() ?? '',
      laborCost: json['laborCost']?.toString() ?? '',
      partsCost: json['partsCost']?.toString() ?? '',
      employeeId: json['employeeId']?.toString() ?? '',
      mechanicName: json['mechanicName']?.toString() ?? '',
      assignedDateTime: json['assignedDateTime']?.toString() ?? '',
      partName: json['partName']?.toString() ?? '',
      partCode: json['partCode']?.toString() ?? '',
      quantityRequired: json['quantityRequired']?.toString() ?? '',
      partPrice: json['partPrice']?.toString() ?? '',
      partRequestStatus: json['partRequestStatus']?.toString() ?? 'none',
      orderPriority: json['orderPriority'] is int
          ? json['orderPriority'] as int
          : int.tryParse(
              json['orderPriority']?.toString() ??
                  json['pinnedPriority']?.toString() ??
                  '',
            ),
      canvasPositionX: (json['canvasPositionX'] as num?)?.toDouble(),
      canvasPositionY: (json['canvasPositionY'] as num?)?.toDouble(),
      notes: ((json['notes'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (Map<dynamic, dynamic> note) =>
                JobCardNote.fromJson(Map<String, dynamic>.from(note)),
          )
          .toList(),
    );
  }
}
