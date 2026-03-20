import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/services/cloudinary_client.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileController extends GetxController {
  EditProfileController({
    CloudinaryClient? cloudinaryClient,
    ImagePicker? imagePicker,
  })  : _cloudinaryClient = cloudinaryClient ?? CloudinaryClient(),
        _imagePicker = imagePicker ?? ImagePicker();

  final CloudinaryClient _cloudinaryClient;
  final ImagePicker _imagePicker;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController bioController = TextEditingController();

  String screenTitle = 'Edit Profile';
  String selectedGender = 'Male';
  bool isSaving = false;
  bool isUploadingMedia = false;
  File? profileImageFile;
  String profileImageUrl = '';

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final UserProfileData profile = await ProfileService.to.getProfile();
    nameController.text = profile.name;
    emailController.text = profile.email;
    mobileController.text = profile.mobileNumber;
    addressController.text = profile.address;
    dateOfBirthController.text = profile.dateOfBirth;
    bioController.text = profile.bio;
    selectedGender = profile.gender.isEmpty ? 'Male' : profile.gender;
    profileImageUrl = profile.photoUrl;
    update();
  }

  Future<void> pickProfileImage() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (file == null) return;
      profileImageFile = File(file.path);
      update();
    } catch (_) {
      Get.snackbar(
        'Image error',
        'Unable to pick profile image.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = DateTime.tryParse(
          _toIsoDate(dateOfBirthController.text),
        ) ??
        DateTime(now.year - 18, now.month, now.day);

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: now,
    );

    if (pickedDate == null) return;

    dateOfBirthController.text = _formatDate(pickedDate);
    update();
  }

  void selectGender(String gender) {
    selectedGender = gender;
    update();
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    final String name = nameController.text.trim();
    final String email = emailController.text.trim();
    final String mobile = mobileController.text.trim();
    final String address = addressController.text.trim();
    final String dateOfBirth = dateOfBirthController.text.trim();
    final String bio = bioController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        mobile.isEmpty ||
        address.isEmpty ||
        dateOfBirth.isEmpty ||
        bio.isEmpty) {
      Get.snackbar(
        'Missing fields',
        'Please complete all editable profile fields.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Invalid email',
        'Please enter a valid email address.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSaving = true;
    update();

    try {
      final UserProfileData current = await ProfileService.to.getProfile();
      String nextPhotoUrl = current.photoUrl;

      if (profileImageFile != null) {
        isUploadingMedia = true;
        update();
        final CloudinaryUploadResult imageUpload = await _cloudinaryClient.uploadImage(
          profileImageFile!,
          folderPath: 'garage_hub/profile_images',
          publicId: current.uid,
        );
        nextPhotoUrl = imageUpload.secureUrl;
        profileImageUrl = nextPhotoUrl;
        isUploadingMedia = false;
      }

      final UserProfileData updated = current.copyWith(
        name: name,
        email: email,
        mobileNumber: mobile,
        address: address,
        dateOfBirth: dateOfBirth,
        gender: selectedGender,
        bio: bio,
        photoUrl: nextPhotoUrl,
      );

      await ProfileService.to.updateProfile(updated);

      Get.snackbar(
        'Profile updated',
        'Your profile has been saved.',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.back();
    } catch (e) {
      isUploadingMedia = false;
      Get.snackbar(
        'Update failed',
        e is StateError
            ? e.message.toString()
            : 'Unable to save profile. If you changed email, please re-login and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving = false;
      update();
    }
  }

  String _formatDate(DateTime value) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final String day = value.day.toString().padLeft(2, '0');
    return '$day ${months[value.month - 1]} ${value.year}';
  }

  String _toIsoDate(String value) {
    final List<String> parts = value.split(' ');
    if (parts.length != 3) return value;

    const Map<String, String> months = <String, String>{
      'Jan': '01',
      'Feb': '02',
      'Mar': '03',
      'Apr': '04',
      'May': '05',
      'Jun': '06',
      'Jul': '07',
      'Aug': '08',
      'Sep': '09',
      'Oct': '10',
      'Nov': '11',
      'Dec': '12',
    };

    return '${parts[2]}-${months[parts[1]] ?? '01'}-${parts[0]}';
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    addressController.dispose();
    dateOfBirthController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
