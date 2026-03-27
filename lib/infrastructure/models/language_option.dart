import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';

class LanguageOption {
  const LanguageOption({
    required this.id,
    required this.labelKey,
    required this.name,
    required this.flag,
  });

  final String id;
  final String labelKey;
  final String name;
  final String flag;

  String get label => labelKey.tr;
}

const List<LanguageOption> defaultLanguageOptions = <LanguageOption>[
  LanguageOption(
    id: 'en_us',
    labelKey: AppConstants.englishUsLanguageText,
    name: 'English (US)',
    flag: '🇺🇸',
  ),
];

LanguageOption? findLanguageOptionByValue(String value) {
  for (final LanguageOption option in defaultLanguageOptions) {
    if (option.id == value || option.name == value) {
      return option;
    }
  }
  return null;
}
