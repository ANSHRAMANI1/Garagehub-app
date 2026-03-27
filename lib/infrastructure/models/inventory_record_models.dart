import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? _readDate(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return null;
}

class PartRecordModel {
  const PartRecordModel({
    required this.documentId,
    required this.code,
    required this.date,
    required this.partName,
    required this.category,
    required this.vendorName,
    required this.stockQuantity,
    required this.price,
    required this.manufacturerName,
    required this.warranty,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String documentId;
  final String code;
  final String date;
  final String partName;
  final String category;
  final String vendorName;
  final int stockQuantity;
  final int price;
  final String manufacturerName;
  final String warranty;
  final String imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PartRecordModel copyWith({
    String? documentId,
    String? code,
    String? date,
    String? partName,
    String? category,
    String? vendorName,
    int? stockQuantity,
    int? price,
    String? manufacturerName,
    String? warranty,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PartRecordModel(
      documentId: documentId ?? this.documentId,
      code: code ?? this.code,
      date: date ?? this.date,
      partName: partName ?? this.partName,
      category: category ?? this.category,
      vendorName: vendorName ?? this.vendorName,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      price: price ?? this.price,
      manufacturerName: manufacturerName ?? this.manufacturerName,
      warranty: warranty ?? this.warranty,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'documentId': documentId,
      'code': code,
      'date': date,
      'partName': partName,
      'category': category,
      'vendorName': vendorName,
      'stockQuantity': stockQuantity,
      'price': price,
      'manufacturerName': manufacturerName,
      'warranty': warranty,
      'imageUrl': imageUrl,
    };
  }

  factory PartRecordModel.fromJson(Map<String, dynamic> json) {
    return PartRecordModel(
      documentId: (json['documentId'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      partName: (json['partName'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      vendorName: (json['vendorName'] ?? '').toString(),
      stockQuantity: _readInt(json['stockQuantity']),
      price: _readInt(json['price']),
      manufacturerName: (json['manufacturerName'] ?? '').toString(),
      warranty: (json['warranty'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }
}

class VendorRecordModel {
  const VendorRecordModel({
    required this.documentId,
    required this.code,
    required this.contactPersonName,
    required this.vendorName,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.categories,
    required this.gender,
    required this.logoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String documentId;
  final String code;
  final String contactPersonName;
  final String vendorName;
  final String mobileNumber;
  final String email;
  final String address;
  final List<String> categories;
  final String gender;
  final String logoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  VendorRecordModel copyWith({
    String? documentId,
    String? code,
    String? contactPersonName,
    String? vendorName,
    String? mobileNumber,
    String? email,
    String? address,
    List<String>? categories,
    String? gender,
    String? logoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VendorRecordModel(
      documentId: documentId ?? this.documentId,
      code: code ?? this.code,
      contactPersonName: contactPersonName ?? this.contactPersonName,
      vendorName: vendorName ?? this.vendorName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      categories: categories ?? this.categories,
      gender: gender ?? this.gender,
      logoUrl: logoUrl ?? this.logoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'documentId': documentId,
      'code': code,
      'contactPersonName': contactPersonName,
      'vendorName': vendorName,
      'mobileNumber': mobileNumber,
      'email': email,
      'address': address,
      'categories': categories,
      'gender': gender,
      'logoUrl': logoUrl,
    };
  }

  factory VendorRecordModel.fromJson(Map<String, dynamic> json) {
    return VendorRecordModel(
      documentId: (json['documentId'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      contactPersonName: (json['contactPersonName'] ?? '').toString(),
      vendorName: (json['vendorName'] ?? '').toString(),
      mobileNumber: (json['mobileNumber'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      categories: ((json['categories'] as List<dynamic>?) ?? const <dynamic>[])
          .map((dynamic value) => value.toString().trim())
          .where((String value) => value.isNotEmpty)
          .toList(),
      gender: (json['gender'] ?? '').toString(),
      logoUrl: (json['logoUrl'] ?? '').toString(),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }
}

class PurchaseOrderRecordModel {
  const PurchaseOrderRecordModel({
    required this.documentId,
    required this.code,
    required this.purchaseDate,
    required this.vendorName,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.manufacturerName,
    required this.partName,
    required this.price,
    required this.quantity,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String documentId;
  final String code;
  final String purchaseDate;
  final String vendorName;
  final String mobileNumber;
  final String email;
  final String address;
  final String manufacturerName;
  final String partName;
  final int price;
  final int quantity;
  final int amount;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PurchaseOrderRecordModel copyWith({
    String? documentId,
    String? code,
    String? purchaseDate,
    String? vendorName,
    String? mobileNumber,
    String? email,
    String? address,
    String? manufacturerName,
    String? partName,
    int? price,
    int? quantity,
    int? amount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PurchaseOrderRecordModel(
      documentId: documentId ?? this.documentId,
      code: code ?? this.code,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      vendorName: vendorName ?? this.vendorName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      manufacturerName: manufacturerName ?? this.manufacturerName,
      partName: partName ?? this.partName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'documentId': documentId,
      'code': code,
      'purchaseDate': purchaseDate,
      'vendorName': vendorName,
      'mobileNumber': mobileNumber,
      'email': email,
      'address': address,
      'manufacturerName': manufacturerName,
      'partName': partName,
      'price': price,
      'quantity': quantity,
      'qty': quantity,
      'amount': amount,
      'status': status,
      'poNo': code,
      'date': purchaseDate,
      'mobile': mobileNumber,
      'stockName': partName,
    };
  }

  factory PurchaseOrderRecordModel.fromJson(Map<String, dynamic> json) {
    final int price = _readInt(json['price']);
    final int quantity = _readInt(json['quantity'] ?? json['qty']);
    return PurchaseOrderRecordModel(
      documentId: (json['documentId'] ?? '').toString(),
      code: (json['code'] ?? json['poNo'] ?? '').toString(),
      purchaseDate: (json['purchaseDate'] ?? json['date'] ?? '').toString(),
      vendorName: (json['vendorName'] ?? '').toString(),
      mobileNumber: (json['mobileNumber'] ?? json['mobile'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      manufacturerName: (json['manufacturerName'] ?? '').toString(),
      partName: (json['partName'] ?? json['stockName'] ?? '').toString(),
      price: price,
      quantity: quantity,
      amount: _readInt(json['amount']) == 0
          ? price * quantity
          : _readInt(json['amount']),
      status: (json['status'] ?? 'In Transit').toString(),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }
}

int _readInt(dynamic value) {
  if (value is int) {
    return value;
  }
  return int.tryParse((value ?? '').toString()) ?? 0;
}
