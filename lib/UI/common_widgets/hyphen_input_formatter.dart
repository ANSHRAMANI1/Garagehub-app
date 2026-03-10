import 'package:flutter/services.dart';

class HyphenInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (newText.length > 3 && newText.length <= 5) {
      newText = '${newText.substring(0, 3)}-${newText.substring(3)}';
    } else if (newText.length > 5) {
      newText = '${newText.substring(0, 3)}-${newText.substring(3, 5)}-${newText.substring(5)}';
    } else if (newText.length > 9) {
      newText = '${newText.substring(0, 3)}-${newText.substring(3, 5)}-${newText.substring(5, 9)}';
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class MiniHyphenInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (newText.length > 2 && newText.length <= 4) {
      newText = '${newText.substring(0, 2)}-${newText.substring(2)}';
    } else if (newText.length > 4) {
      newText = '${newText.substring(0, 2)}-${newText.substring(2, 9)}';
    }
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
