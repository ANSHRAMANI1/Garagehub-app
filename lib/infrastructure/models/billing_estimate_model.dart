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
}
