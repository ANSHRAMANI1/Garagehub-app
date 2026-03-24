import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerRecordModel {
  const CustomerRecordModel({
    required this.documentId,
    required this.emailKey,
    required this.email,
    required this.name,
    required this.mobileNumber,
    required this.alternateMobileNumber,
    required this.address,
    required this.dateOfBirth,
    required this.gender,
    required this.vehicleNumber,
    required this.photoUrl,
    required this.bio,
    required this.linkedUserUid,
    required this.createdAt,
    required this.updatedAt,
  });

  final String documentId;
  final String emailKey;
  final String email;
  final String name;
  final String mobileNumber;
  final String alternateMobileNumber;
  final String address;
  final String dateOfBirth;
  final String gender;
  final String vehicleNumber;
  final String photoUrl;
  final String bio;
  final String linkedUserUid;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  factory CustomerRecordModel.empty(String email) {
    final String normalizedEmail = normalizeEmail(email);
    return CustomerRecordModel(
      documentId: normalizedEmail,
      emailKey: normalizedEmail,
      email: normalizedEmail,
      name: '',
      mobileNumber: '',
      alternateMobileNumber: '',
      address: '',
      dateOfBirth: '',
      gender: '',
      vehicleNumber: '',
      photoUrl: '',
      bio: '',
      linkedUserUid: '',
      createdAt: null,
      updatedAt: null,
    );
  }

  CustomerRecordModel copyWith({
    String? documentId,
    String? emailKey,
    String? email,
    String? name,
    String? mobileNumber,
    String? alternateMobileNumber,
    String? address,
    String? dateOfBirth,
    String? gender,
    String? vehicleNumber,
    String? photoUrl,
    String? bio,
    String? linkedUserUid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CustomerRecordModel(
      documentId: documentId ?? this.documentId,
      emailKey: emailKey ?? this.emailKey,
      email: email ?? this.email,
      name: name ?? this.name,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      alternateMobileNumber:
          alternateMobileNumber ?? this.alternateMobileNumber,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      linkedUserUid: linkedUserUid ?? this.linkedUserUid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'documentId': documentId,
      'emailKey': emailKey,
      'email': email,
      'name': name,
      'mobileNumber': mobileNumber,
      'alternateMobileNumber': alternateMobileNumber,
      'address': address,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'vehicleNumber': vehicleNumber,
      'photoUrl': photoUrl,
      'bio': bio,
      'linkedUserUid': linkedUserUid,
    };
  }

  factory CustomerRecordModel.fromJson(Map<String, dynamic> json) {
    return CustomerRecordModel(
      documentId: (json['documentId'] ?? '').toString(),
      emailKey: (json['emailKey'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      mobileNumber: (json['mobileNumber'] ?? '').toString(),
      alternateMobileNumber:
          (json['alternateMobileNumber'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      dateOfBirth: (json['dateOfBirth'] ?? '').toString(),
      gender: (json['gender'] ?? '').toString(),
      vehicleNumber: (json['vehicleNumber'] ?? '').toString(),
      photoUrl: (json['photoUrl'] ?? '').toString(),
      bio: (json['bio'] ?? '').toString(),
      linkedUserUid: (json['linkedUserUid'] ?? '').toString(),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  static DateTime? _readDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }
}
