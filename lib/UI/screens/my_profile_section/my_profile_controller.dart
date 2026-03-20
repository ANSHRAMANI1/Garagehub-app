import 'dart:io';

import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';

class ProfileInfoField {
  const ProfileInfoField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class MyProfileController extends GetxController {
  String screenTitle = 'My Profile';
  String sectionTitle = 'General information';
  String roleLabel = 'Mechanic';
  String bioLabel = 'Bio';

  String userName = 'Zeo Lever';
  String userEmail = 'Zeo Lever@example.com';
  String mobileNumber = '9988776655';
  String address = 'Katargam, surat';
  String dateOfBirth = '05 Feb 2000';
  String gender = 'Male';
  String bio =
      'Admin of the Garage Management System with full access to operations, reports, and user management.';

  File? profileImagePath;
  String profileImageUrl = '';

  List<ProfileInfoField> primaryFields = const <ProfileInfoField>[];
  List<ProfileInfoField> secondaryFields = const <ProfileInfoField>[];

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final UserProfileData profile = await ProfileService.to.getProfile();

    userName = profile.name;
    userEmail = profile.email;
    roleLabel = profile.role;
    mobileNumber = profile.mobileNumber;
    address = profile.address;
    dateOfBirth = profile.dateOfBirth;
    gender = profile.gender;
    bio = profile.bio;
    profileImageUrl = profile.photoUrl;

    primaryFields = <ProfileInfoField>[
      ProfileInfoField(label: 'Name', value: userName),
      ProfileInfoField(label: 'Email', value: userEmail),
      ProfileInfoField(label: 'Mobile no.', value: mobileNumber),
      ProfileInfoField(label: 'Address', value: address),
    ];

    secondaryFields = <ProfileInfoField>[
      ProfileInfoField(label: 'Date of birth', value: dateOfBirth),
      ProfileInfoField(label: 'Gender', value: gender),
    ];

    update();
  }

  void onBack() {
    Get.back();
  }

  Future<void> onEdit() async {
    await Get.toNamed(RoutesConstants.editProfileScreen);
    await loadProfile();
  }
}
