import 'package:cloud_firestore/cloud_firestore.dart';

class BillingEstimateModel {
  BillingEstimateModel({
    this.id = '',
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
    this.laborCost = 0,
    this.partsCost = 0,
    this.partName = '',
    this.partCode = '',
    this.quantityRequired = 0,
    this.partPrice = 0,
    this.status = 'approved',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String customerName;
  final String email;
  final String mobileNumber;
  final String address;
  final String brandName;
  final String vehicleType;
  final String vehicleNumber;
  final String fuelType;
  final String vehicleMake;
  final String yearOfManufacture;
  final int laborCost;
  final int partsCost;
  final String partName;
  final String partCode;
  final int quantityRequired;
  final int partPrice;
  final String status;
  final DateTime createdAt;

  int get subTotal => laborCost + partsCost;
  int get gstAmount => ((subTotal * 18) / 100).round();
  int get totalAmount => subTotal + gstAmount;

  BillingEstimateModel copyWith({
    String? id,
    String? customerName,
    String? email,
    String? mobileNumber,
    String? address,
    String? brandName,
    String? vehicleType,
    String? vehicleNumber,
    String? fuelType,
    String? vehicleMake,
    String? yearOfManufacture,
    int? laborCost,
    int? partsCost,
    String? partName,
    String? partCode,
    int? quantityRequired,
    int? partPrice,
    String? status,
    DateTime? createdAt,
  }) {
    return BillingEstimateModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      address: address ?? this.address,
      brandName: brandName ?? this.brandName,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      fuelType: fuelType ?? this.fuelType,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      yearOfManufacture: yearOfManufacture ?? this.yearOfManufacture,
      laborCost: laborCost ?? this.laborCost,
      partsCost: partsCost ?? this.partsCost,
      partName: partName ?? this.partName,
      partCode: partCode ?? this.partCode,
      quantityRequired: quantityRequired ?? this.quantityRequired,
      partPrice: partPrice ?? this.partPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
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
      'laborCost': laborCost,
      'partsCost': partsCost,
      'partName': partName,
      'partCode': partCode,
      'quantityRequired': quantityRequired,
      'partPrice': partPrice,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory BillingEstimateModel.fromJson(
    Map<String, dynamic> json, {
    String documentId = '',
  }) {
    final dynamic createdAtRaw = json['createdAt'];
    DateTime? parsedCreatedAt;
    if (createdAtRaw is Timestamp) {
      parsedCreatedAt = createdAtRaw.toDate();
    } else if (createdAtRaw is DateTime) {
      parsedCreatedAt = createdAtRaw;
    }

    return BillingEstimateModel(
      id: (json['id'] ?? documentId).toString(),
      customerName: (json['customerName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      mobileNumber: (json['mobileNumber'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      brandName: (json['brandName'] ?? '').toString(),
      vehicleType: (json['vehicleType'] ?? '').toString(),
      vehicleNumber: (json['vehicleNumber'] ?? '').toString(),
      fuelType: (json['fuelType'] ?? '').toString(),
      vehicleMake: (json['vehicleMake'] ?? '').toString(),
      yearOfManufacture: (json['yearOfManufacture'] ?? '').toString(),
      laborCost: _readInt(json['laborCost']),
      partsCost: _readInt(json['partsCost']),
      partName: (json['partName'] ?? '').toString(),
      partCode: (json['partCode'] ?? '').toString(),
      quantityRequired: _readInt(json['quantityRequired']),
      partPrice: _readInt(json['partPrice']),
      status: (json['status'] ?? 'approved').toString(),
      createdAt: parsedCreatedAt,
    );
  }
}

int _readInt(dynamic value) {
  if (value is int) {
    return value;
  }
  return int.tryParse((value ?? '').toString()) ?? 0;
}
