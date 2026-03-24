import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/customer_record_model.dart';
import 'package:garage_hub/infrastructure/services/customer_service.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';

class UserProfileData {
  const UserProfileData({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.mobileNumber,
    required this.address,
    required this.dateOfBirth,
    required this.gender,
    required this.bio,
    required this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final String role;
  final String mobileNumber;
  final String address;
  final String dateOfBirth;
  final String gender;
  final String bio;
  final String photoUrl;

  UserProfileData copyWith({
    String? uid,
    String? name,
    String? email,
    String? role,
    String? mobileNumber,
    String? address,
    String? dateOfBirth,
    String? gender,
    String? bio,
    String? photoUrl,
  }) {
    return UserProfileData(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class ProfileService extends GetxService {
  static ProfileService get to => Get.find<ProfileService>();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserProfileData? profile;

  Future<UserProfileData> loadProfile() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user found.');
    }

    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _firestore.collection('users').doc(user.uid).get();
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final String resolvedEmail = _stringValue(data['email']) ??
        user.email ??
        await SharedPreferenceService.getUserDetail ??
        '';
    final CustomerRecordModel? customer =
        await CustomerService.to.getCustomerByEmail(resolvedEmail);
    final String resolvedRole = _stringValue(data['role']) ??
        await SharedPreferenceService.getStringValue(StorageConstants.userRole) ??
        'Customer';
    final bool isCustomerRole = resolvedRole.trim().toLowerCase() == 'customer';

    profile = UserProfileData(
      uid: user.uid,
      name: (isCustomerRole ? _stringValue(customer?.name) : null) ??
          _stringValue(data['displayName']) ??
          user.displayName ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userName,
          ) ??
          'User',
      email: (customer?.email.isNotEmpty == true ? customer!.email : null) ??
          resolvedEmail,
      role: resolvedRole,
      mobileNumber: (isCustomerRole ? _stringValue(customer?.mobileNumber) : null) ??
          _stringValue(data['mobileNumber']) ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userMobileNumber,
          ) ??
          '',
      address: (isCustomerRole ? _stringValue(customer?.address) : null) ??
          _stringValue(data['address']) ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userAddress,
          ) ??
          '',
      dateOfBirth: (isCustomerRole ? _stringValue(customer?.dateOfBirth) : null) ??
          _stringValue(data['dateOfBirth']) ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userDateOfBirth,
          ) ??
          '',
      gender: (isCustomerRole ? _stringValue(customer?.gender) : null) ??
          _stringValue(data['gender']) ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userGender,
          ) ??
          'Male',
      bio: (isCustomerRole ? _stringValue(customer?.bio) : null) ??
          _stringValue(data['bio']) ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userBio,
          ) ??
          '',
      photoUrl: (isCustomerRole ? _stringValue(customer?.photoUrl) : null) ??
          _stringValue(data['photoURL']) ??
          user.photoURL ??
          await SharedPreferenceService.getStringValue(
            StorageConstants.userPhoto,
          ) ??
          '',
    );

    await _persistProfileLocally(profile!);
    if (isCustomerRole && profile!.email.trim().isNotEmpty) {
      await CustomerService.to.syncProfile(profile: profile!);
    }
    return profile!;
  }

  Future<UserProfileData> getProfile() async {
    return profile ?? await loadProfile();
  }

  Future<void> updateProfile(UserProfileData updatedProfile) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user found.');
    }

    final UserProfileData? currentProfile = profile;

    if (updatedProfile.email.trim() != (user.email ?? '').trim()) {
      await user.verifyBeforeUpdateEmail(updatedProfile.email.trim());
    }

    if (updatedProfile.name.trim() != (user.displayName ?? '').trim()) {
      await user.updateDisplayName(updatedProfile.name.trim());
    }

    final bool isCustomerRole =
        updatedProfile.role.trim().toLowerCase() == 'customer';

    await _firestore.collection('users').doc(user.uid).set(
      <String, dynamic>{
        'uid': user.uid,
        'email': updatedProfile.email.trim(),
        'emailKey': updatedProfile.email.trim().toLowerCase(),
        'role': updatedProfile.role,
        'displayName': updatedProfile.name.trim(),
        'photoURL': updatedProfile.photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!isCustomerRole) ...<String, dynamic>{
          'mobileNumber': updatedProfile.mobileNumber.trim(),
          'address': updatedProfile.address.trim(),
          'dateOfBirth': updatedProfile.dateOfBirth.trim(),
          'gender': updatedProfile.gender.trim(),
          'bio': updatedProfile.bio.trim(),
        },
      },
      SetOptions(merge: true),
    );

    await user.reload();
    profile = updatedProfile.copyWith(
      email: updatedProfile.email.trim(),
      name: updatedProfile.name.trim(),
      mobileNumber: updatedProfile.mobileNumber.trim(),
      address: updatedProfile.address.trim(),
      dateOfBirth: updatedProfile.dateOfBirth.trim(),
      gender: updatedProfile.gender.trim(),
      bio: updatedProfile.bio.trim(),
    );
    await _persistProfileLocally(profile!);
    if (isCustomerRole) {
      await CustomerService.to.syncProfile(
        profile: profile!,
        previousEmail: currentProfile?.email ?? '',
      );
    }
  }

  Future<void> _persistProfileLocally(UserProfileData profile) async {
    try {
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userName,
        profile.name,
      );
      await SharedPreferenceService.saveUserDetail(profile.email);
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userRole,
        profile.role,
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userMobileNumber,
        profile.mobileNumber,
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userAddress,
        profile.address,
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userDateOfBirth,
        profile.dateOfBirth,
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userGender,
        profile.gender,
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userBio,
        profile.bio,
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userPhoto,
        profile.photoUrl,
      );
    } catch (e) {
      log('ProfileService → local persistence failed: $e');
    }
  }

  String? _stringValue(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }
}
