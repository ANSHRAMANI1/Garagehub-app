import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_routes.dart';
import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:garage_hub/infrastructure/services/customer_service.dart';
import 'package:garage_hub/infrastructure/services/fcm_service.dart';
import 'package:garage_hub/infrastructure/services/profile_service.dart';
import 'package:garage_hub/infrastructure/services/permission_service.dart';
import 'package:garage_hub/infrastructure/services/android_home_widget_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:garage_hub/infrastructure/shared/shared_preference_service.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable user state
  Rx<User?> firebaseUser = Rx<User?>(null);

  // ── Helper Methods for Shared Preferences ──
  Future<void> _saveUserToPreferences(User user) async {
    try {
      await SharedPreferenceService.saveLoggedIn(true);
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userIdConstant,
        user.uid,
      );
      await SharedPreferenceService.saveUserDetail(user.email ?? '');
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userName,
        user.displayName ?? '',
      );
      await SharedPreferenceService.saveStringValue(
        StorageConstants.userPhoto,
        user.photoURL ?? '',
      );
      log('AuthService → User data saved to preferences');
    } catch (e) {
      log('AuthService → Error saving user to preferences: $e');
    }
  }

  Future<void> _clearUserFromPreferences() async {
    try {
      await SharedPreferenceService.removeAuthToken();
      await SharedPreferenceService.removeRefreshToken();
      await SharedPreferenceService.saveLoggedIn(false);
      log('AuthService → User data cleared from preferences');
    } catch (e) {
      log('AuthService → Error clearing user from preferences: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
  }

  Future<bool> hasActiveSession() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _saveUserToPreferences(user);
      return true;
    }

    await _clearUserFromPreferences();
    return false;
  }

  Future<void> navigateToHome() async {
    final String homeRoute = await _resolveHomeRoute();
    if (homeRoute == RoutesConstants.homeReceptionistScreen) {
      Get.offAllNamed(homeRoute);
      return;
    }

    final neededPermissions = await PermissionService.getNeededPermissions();
    if (neededPermissions.isNotEmpty) {
      Get.offAllNamed(_routeForPermission(neededPermissions.first));
      return;
    }

    Get.offAllNamed(homeRoute);
  }

  void navigateToLogin() {
    Get.offAllNamed(RoutesConstants.loginScreen);
  }

  // ── Register with Email & Password ──
  Future<UserCredential?> registerWithEmailAndPassword(String email, String password, String role) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Sending email verification
      await userCredential.user?.sendEmailVerification();
      
      // Save details to Firestore
      if (userCredential.user != null) {
        await _saveUserToFirestore(userCredential.user!, role);
        await _saveUserToPreferences(userCredential.user!);
        await FCMService.instance.syncCurrentUserToken();
        await AndroidHomeWidgetService.syncMechanicWidget();
      }
      
      log('AuthService → Registered standard user: ${userCredential.user?.email} as $role');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      _handleAuthException(e);
      return null;
    } catch (e) {
      log('AuthService → registration error: $e');
      _showErrorSnackbar('An unexpected error occurred during registration.');
      return null;
    }
  }



  // ── Login with Email & Password ──
  Future<UserCredential?> loginWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Save user data to preferences after successful login
      if (userCredential.user != null) {
        await _saveUserToPreferences(userCredential.user!);
        await FCMService.instance.syncCurrentUserToken();
        await AndroidHomeWidgetService.syncMechanicWidget();
      }
      
      log('AuthService → Logged in: ${userCredential.user?.email}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      _handleAuthException(e);
      return null;
    } catch (e,s) {
      log('AuthService → login error: $e $s');
      _showErrorSnackbar('An unexpected error occurred during login.');
      return null;
    }
  }



  // ── Sign in with Google ──
  Future<UserCredential?> signInWithGoogle({bool isRegister = false, String? role}) async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // The user canceled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      UserCredential userCredential = await _auth.signInWithCredential(credential);
      log('AuthService → Signed in with Google: ${userCredential.user?.email}');
      
      // Save user to Firestore if registration
      if (isRegister && userCredential.user != null && role != null) {
         // Check if user already exists to prevent overriding existing roles
         final docRef = _firestore.collection('users').doc(userCredential.user!.uid);
         final docSnap = await docRef.get();
         if (!docSnap.exists) {
           await _saveUserToFirestore(userCredential.user!, role);
         }
      }
      
      // Save user data to preferences after successful sign-in
      if (userCredential.user != null) {
        await _saveUserToPreferences(userCredential.user!);
        await FCMService.instance.syncCurrentUserToken();
        await AndroidHomeWidgetService.syncMechanicWidget();
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      _handleAuthException(e);
      return null;
    } on Exception catch (e) {
      // PlatformException is common for Google Sign-In misconfiguration (e.g. SHA-1)
      log('AuthService → Google sign-in exception: $e');
      _showErrorSnackbar('Google Sign-In failed: ${e.toString()}');
      return null;
    } catch (e) {
      log('AuthService → Google sign-in error: $e');
      _showErrorSnackbar('An unexpected error occurred during Google sign-in: $e');
      return null;
    }
  }

  // ── Send Password Reset Email ──
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      log('AuthService → Password reset email sent to: $email');
      return true;
    } on FirebaseAuthException catch (e) {
      _handleAuthException(e);
      return false;
    } catch (e) {
      log('AuthService → Password reset error: $e');
      _showErrorSnackbar('An unexpected error occurred sending reset email.');
      return false;
    }
  }

  // ── Sign Out ──
  Future<void> signOut() async {
    try {
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.disconnect();
      }
    } catch (e) {
      log('AuthService → Google disconnect skipped: $e');
    }

    try {
      await _googleSignIn.signOut();
    } catch (e) {
      log('AuthService → Google sign-out skipped: $e');
    }

    await _auth.signOut();
    await _clearUserFromPreferences();
    await AndroidHomeWidgetService.syncMechanicWidget();
    log('AuthService → User signed out');
  }

  Future<void> signOutAndRedirectToLogin() async {
    await signOut();
    navigateToLogin();
  }

  String _routeForPermission(String permission) {
    switch (permission) {
      case 'camera':
        return RoutesConstants.cameraPermissionScreen;
      case 'notification':
        return RoutesConstants.notificationPermissionScreen;
      case 'storage':
        return RoutesConstants.storagePermissionScreen;
      default:
        return RoutesConstants.homeScreen;
    }
  }

  Future<String> _resolveHomeRoute() async {
    try {
      final UserProfileData profile = await ProfileService.to.loadProfile();
      final String role = _normalizeRole(profile.role);
      final String? route = _routeForRole(role);
      if (route != null) {
        return route;
      }
    } catch (e) {
      log('AuthService → Failed to resolve role: $e');
    }

    final String? storedRole =
        await SharedPreferenceService.getStringValue(StorageConstants.userRole);
    final String fallbackRole = _normalizeRole(storedRole ?? '');
    return _routeForRole(fallbackRole) ?? RoutesConstants.homeScreen;
  }

  String _normalizeRole(String role) {
    final String trimmed = role.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return trimmed.replaceAll(RegExp(r'''^['"]|['"]$'''), '').toLowerCase();
  }

  String? _routeForRole(String role) {
    if (role == AppConstants.mechanicText.toLowerCase()) {
      return RoutesConstants.homeScreen;
    }
    if (role == AppConstants.customerText.toLowerCase()) {
      return RoutesConstants.homeCustomerScreen;
    }
    if (role == AppConstants.receptionistText.toLowerCase()) {
      return RoutesConstants.homeReceptionistScreen;
    }
    if (role == 'receptionnist') {
      return RoutesConstants.homeReceptionistScreen;
    }
    if (role == AppConstants.inventoryManagerRoleText.toLowerCase() ||
        role == 'inventory manager' ||
        role == 'inventry manager' ||
        role == 'inventory_manager' ||
        role == 'inventry_manager') {
      return RoutesConstants.homeInventoryManagerScreen;
    }
    return null;
  }

  // ── Firestore Logic ──
  Future<void> _saveUserToFirestore(User user, String role) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'emailKey': (user.email ?? '').trim().toLowerCase(),
        'role': role,
        'displayName': user.displayName ?? '',
        'photoURL': user.photoURL ?? '',
        'verified': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (_normalizeRole(role) == AppConstants.customerText.toLowerCase() &&
          (user.email ?? '').trim().isNotEmpty) {
        await CustomerService.to.syncProfile(
          profile: UserProfileData(
            uid: user.uid,
            name: user.displayName ?? '',
            email: user.email ?? '',
            role: role,
            mobileNumber: '',
            address: '',
            dateOfBirth: '',
            gender: '',
            bio: '',
            photoUrl: user.photoURL ?? '',
          ),
        );
      }
      log('AuthService → Firestore document saved for user ${user.uid}');
    } catch (e) {
      log('AuthService → Error saving to Firestore: $e');
    }
  }

  // ── Error Handling Helper ──
  void _handleAuthException(FirebaseAuthException e) {
    String message = 'An error occurred';
    
    switch (e.code) {
      case 'weak-password':
        message = 'The password provided is too weak.';
        break;
      case 'email-already-in-use':
        message = 'The account already exists for that email.';
        break;
      case 'user-not-found':
        message = 'No user found for that email.';
        break;
      case 'wrong-password':
        message = 'Wrong password provided.';
        break;
      case 'invalid-email':
        message = 'The email address is invalid.';
        break;
      case 'user-disabled':
        message = 'This user has been disabled.';
        break;
      case 'invalid-credential':
        message = 'Invalid credentials provided.';
        break;
      default:
        message = e.message ?? 'Authentication error';
    }
    
    log('AuthService → FirebaseAuthException: ${e.code} - ${e.message}');
    _showErrorSnackbar(message);
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Authentication Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      borderRadius: 8,
    );
  }
}
