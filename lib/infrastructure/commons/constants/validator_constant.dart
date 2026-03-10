import 'package:get/get.dart';

import 'app_constants.dart';

class ValidatorConstant {

  static String? validateName({ String? value}) {
    if(value != null && value.isNotEmpty) {
      return null;
    } else {
      return AppConstants.enterEmailText.tr;
    }
  }

  static String? validateEmail({ String? value}) {
    if(value != null && value.isNotEmpty) {
      final bool emailValid =
      RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
          .hasMatch(value);

      if(!(emailValid)) {
        return AppConstants.enterValidEmailText.tr;
      } else {
        return null;
      }

    } else {
      return AppConstants.enterEmailText.tr;
    }
  }

  static String? validateUserName({ String? value}) {
    if(value != null && value.isNotEmpty) {
      final bool emailValid =
      RegExp(r'^[a-zA-Z][a-zA-Z0-9_.]+[a-zA-Z0-9]$')
          .hasMatch(value);

      if(!(emailValid)) {
        return AppConstants.userNameValidText.tr;
      } else {
        return null;
      }

    } else {
      return AppConstants.enterUserNameValidText.tr;
    }
  }

  static String? validatePassword({ String? value}) {
    if(value != null && value.isNotEmpty) {
      final bool passwordValid =
      RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$')
          .hasMatch(value);

      if(!(passwordValid)) {
        return AppConstants.enterValidPasswordText.tr;
      } else {
        return null;
      }
    } else {
      return AppConstants.enterPasswordText.tr;
    }
  }

  static String? validateConfirmNewPassword({ String? value, String? newPassword}) {
    if(value != null && value.isNotEmpty && newPassword != null && newPassword.isNotEmpty) {

      if(value == newPassword) {
        return null;
      } else {
        return AppConstants.passwordDoNotMatch.tr;
      }

    } else {
      return AppConstants.enterPasswordText.tr;
    }
  }
}