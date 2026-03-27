import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_part_request_status.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';

class JobCardCreationModel {
  String id;
  String jobCardNumber;
  String status;
  DateTime? createdAt;
  DateTime? completedAt;
  String paymentStatus;
  String paymentMethod;
  DateTime? paymentUpdatedAt;
  int diagnosisDurationSeconds;
  int repairDurationSeconds;
  String activeTimerType;
  DateTime? activeTimerStartedAt;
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
  List<String> workRequestedImageUrls;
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
  String inventoryPartId;
  int issuedQuantity;
  int stockAvailableBeforeIssue;
  int stockAvailableAfterIssue;
  DateTime? partRequestedAt;
  DateTime? partApprovedAt;
  List<String> declineReasons;
  int? orderPriority;
  double? canvasPositionX;
  double? canvasPositionY;
  List<JobCardNote> notes;

  JobCardCreationModel({
    this.id = '',
    this.jobCardNumber = '',
    this.status = 'job_card_created',
    this.createdAt,
    this.completedAt,
    this.paymentStatus = 'unpaid',
    this.paymentMethod = '',
    this.paymentUpdatedAt,
    this.diagnosisDurationSeconds = 0,
    this.repairDurationSeconds = 0,
    this.activeTimerType = '',
    this.activeTimerStartedAt,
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
    this.workRequestedImageUrls = const <String>[],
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
    this.inventoryPartId = '',
    this.issuedQuantity = 0,
    this.stockAvailableBeforeIssue = 0,
    this.stockAvailableAfterIssue = 0,
    this.partRequestedAt,
    this.partApprovedAt,
    this.declineReasons = const <String>[],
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
      'completedAt': completedAt,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'paymentUpdatedAt': paymentUpdatedAt,
      'diagnosisDurationSeconds': diagnosisDurationSeconds,
      'repairDurationSeconds': repairDurationSeconds,
      'activeTimerType': activeTimerType,
      'activeTimerStartedAt': activeTimerStartedAt,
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
      'workRequestedImageUrls': workRequestedImageUrls,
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
      'inventoryPartId': inventoryPartId,
      'issuedQuantity': issuedQuantity,
      'stockAvailableBeforeIssue': stockAvailableBeforeIssue,
      'stockAvailableAfterIssue': stockAvailableAfterIssue,
      'partRequestedAt': partRequestedAt,
      'partApprovedAt': partApprovedAt,
      'declineReasons': declineReasons,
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

  List<String> get resolvedWorkRequestedImageUrls {
    final List<String> normalized = workRequestedImageUrls
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList();
    if (normalized.isNotEmpty) {
      return normalized;
    }
    return workRequestedImageUrl.trim().isEmpty
        ? const <String>[]
        : <String>[workRequestedImageUrl.trim()];
  }

  factory JobCardCreationModel.fromJson(
    Map<String, dynamic> json, {
    String id = '',
  }) {
    final DateTime? createdAt = _parseDateTime(json['createdAt']);
    final DateTime? completedAt = _parseDateTime(json['completedAt']);
    final DateTime? paymentUpdatedAt = _parseDateTime(json['paymentUpdatedAt']);

    return JobCardCreationModel(
      id: id,
      jobCardNumber: json['jobCardNumber']?.toString() ?? '',
      status: json['status']?.toString() ?? JobCardStatus.jobCardCreated.value,
      createdAt: createdAt,
      completedAt: completedAt,
      paymentStatus: json['paymentStatus']?.toString() ?? 'unpaid',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      paymentUpdatedAt: paymentUpdatedAt,
      diagnosisDurationSeconds: _parseInt(json['diagnosisDurationSeconds']),
      repairDurationSeconds: _parseInt(json['repairDurationSeconds']),
      activeTimerType: json['activeTimerType']?.toString() ?? '',
      activeTimerStartedAt: _parseDateTime(json['activeTimerStartedAt']),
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
      workRequestedImageUrls:
          ((json['workRequestedImageUrls'] as List<dynamic>?) ??
                  const <dynamic>[])
              .map((dynamic value) => value.toString().trim())
              .where((String value) => value.isNotEmpty)
              .toList(),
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
      inventoryPartId: json['inventoryPartId']?.toString() ?? '',
      issuedQuantity: _parseInt(json['issuedQuantity']),
      stockAvailableBeforeIssue: _parseInt(json['stockAvailableBeforeIssue']),
      stockAvailableAfterIssue: _parseInt(json['stockAvailableAfterIssue']),
      partRequestedAt: _parseDateTime(json['partRequestedAt']),
      partApprovedAt: _parseDateTime(json['partApprovedAt']),
      declineReasons:
          ((json['declineReasons'] as List<dynamic>?) ?? const <dynamic>[])
              .map((dynamic value) => value.toString().trim())
              .where((String value) => value.isNotEmpty)
              .toList(),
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

  static DateTime? _parseDateTime(dynamic rawValue) {
    if (rawValue is Timestamp) {
      return rawValue.toDate();
    }
    if (rawValue is DateTime) {
      return rawValue;
    }
    if (rawValue != null && rawValue is Map && rawValue['seconds'] != null) {
      final int seconds = rawValue['seconds'] as int;
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    }
    return null;
  }

  static int _parseInt(dynamic rawValue) {
    if (rawValue is int) {
      return rawValue;
    }
    if (rawValue is num) {
      return rawValue.toInt();
    }
    return int.tryParse(rawValue?.toString() ?? '') ?? 0;
  }
}
