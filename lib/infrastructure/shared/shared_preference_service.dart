import 'package:garage_hub/infrastructure/commons/constants/storage_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceService {
  static SharedPreferenceService? _instance;
  static SharedPreferences? _preferences;
  Future<SharedPreferenceService> init() async {
    _preferences = await SharedPreferences.getInstance();
    return this;
  }
  static Future<SharedPreferenceService> getInstance() async {
    _instance ??= SharedPreferenceService();
    _preferences ??= await SharedPreferences.getInstance();
    return _instance!;
  }
  // General Methods: ----------------------------------------------------------

  static clearPreference() async {
    await getInstance();
    await _preferences!.clear();
  }
  static Future<void> saveStringValue(String key, String value) async {
    await getInstance();
    await _preferences!.setString(key, value);
  }


  static Future<String?> getStringValue(String key) async {
    await getInstance();
    try {
      return _preferences!.getString(key);
    } catch (e) {
      return null;
    }
  }
  static Future<void> saveBoolValue(String key, bool value) async {
    await getInstance();
    await _preferences!.setBool(key, value);
  }

  static Future<void> saveIntValue(String key, int value) async {
    await getInstance();
    await _preferences!.setInt(key, value);
  }

  static Future<void> saveGuestAccount(String key, bool value) async {
    await getInstance();
    await _preferences!.setBool(key, value);
  }
  static Future<void> saveFCMToken(String token) async {
    await getInstance();
    await _preferences!.setString('fcm_token', token);
  }

  static Future<bool?> getGuestAccount(String key) async {
    await getInstance();
    try {
      return _preferences!.getBool(key);
    } catch (e) {
      return null;
    }
  }

  static Future<bool?> getBoolValue(String key) async {
    await getInstance();
    try {
      return _preferences!.getBool(key);
    } catch (e) {
      return null;
    }
  }

  static Future<int?> getIntValue(String key) async {
    await getInstance();
    try {
      return _preferences!.getInt(key);
    } catch (e) {
      return null;
    }
  }

  //userId
  static Future<int> get getUserId async {
    await getInstance();
    return _preferences!.getInt(StorageConstants.userIdConstant) ?? 0;
  }

  static Future<void> saveUserId(int userId) async {
    await getInstance();
    await _preferences!.setInt(StorageConstants.userIdConstant, userId);
  }

  //userDetail
  static Future<String?> get getUserDetail async {
    await getInstance();
    return _preferences!.getString(StorageConstants.userDetailConstant);
  }

  static Future<void> saveUserDetail(String userDetail) async {
    await getInstance();
    await _preferences!.setString(StorageConstants.userDetailConstant, userDetail);
  }

  //Profile Request Detail
  static Future<String?> get getProfileRequestDetail async {
    await getInstance();
    return _preferences!.getString(StorageConstants.profileRequestDetailConstant);
  }

  static Future<void> saveProfileRequestDetail(String profileRequestDetail) async {
    await getInstance();
    await _preferences!.setString(StorageConstants.profileRequestDetailConstant, profileRequestDetail);
  }



  static Future<void> saveLoggedIn(bool isLoggedIn) async {
    await getInstance();
    await _preferences!.setBool(StorageConstants.isLoggedIn, isLoggedIn);
  }

  static Future<bool> get getLoggedIn async {
    await getInstance();
    return _preferences!.getBool(StorageConstants.isLoggedIn) ?? false;
  }

  static Future<String> get getAuthToken async {
    await getInstance();
    return _preferences!.getString(StorageConstants.authToken) ?? "";
  }

  static Future<void> removeAuthToken() async {
    await getInstance();
    await _preferences!.remove(StorageConstants.userIdConstant);
    // await _preferences!.remove(StorageConstants.authToken);
    await _preferences!.remove(StorageConstants.isLoggedIn);
    await _preferences!.remove(StorageConstants.userDetailConstant);
  }

  static Future<void> saveAuthToken(String saveAuthToken) async {
    await getInstance();
    await _preferences!.setString(StorageConstants.authToken, saveAuthToken);
  }

  static Future<String> get getRefreshToken async {
    await getInstance();
    return _preferences!.getString(StorageConstants.refreshToken) ?? "";
  }

  static Future<void> removeRefreshToken() async {
    await getInstance();
    await _preferences!.remove(StorageConstants.userIdConstant);
    // await _preferences!.remove(StorageConstants.authToken);
    await _preferences!.remove(StorageConstants.isLoggedIn);
    await _preferences!.remove(StorageConstants.userDetailConstant);
  }

  static Future<void> saveRefreshToken(String saveAuthToken) async {
    await getInstance();
    await _preferences!.setString(StorageConstants.refreshToken, saveAuthToken);
  }
}
