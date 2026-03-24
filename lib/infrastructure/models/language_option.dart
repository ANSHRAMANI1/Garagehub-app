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
  LanguageOption(
    id: 'en_ca',
    labelKey: AppConstants.englishCanadaLanguageText,
    name: 'English (Canada)',
    flag: '🇨🇦',
  ),
  LanguageOption(
    id: 'hi_in',
    labelKey: AppConstants.hindiLanguageText,
    name: 'Hindi',
    flag: '🇮🇳',
  ),
  LanguageOption(
    id: 'de_de',
    labelKey: AppConstants.germanLanguageText,
    name: 'German',
    flag: '🇩🇪',
  ),
  LanguageOption(
    id: 'ru_ru',
    labelKey: AppConstants.russianLanguageText,
    name: 'Russian',
    flag: '🇷🇺',
  ),
  LanguageOption(
    id: 'zh_cn',
    labelKey: AppConstants.chineseLanguageText,
    name: 'Chinese',
    flag: '🇨🇳',
  ),
  LanguageOption(
    id: 'tr_tr',
    labelKey: AppConstants.turkishLanguageText,
    name: 'Turkish',
    flag: '🇹🇷',
  ),
  LanguageOption(
    id: 'es_mx',
    labelKey: AppConstants.spanishMexicoLanguageText,
    name: 'Spanish (Mexico)',
    flag: '🇲🇽',
  ),
  LanguageOption(
    id: 'id_id',
    labelKey: AppConstants.indonesianLanguageText,
    name: 'Indonesian',
    flag: '🇮🇩',
  ),
  LanguageOption(
    id: 'ko_kr',
    labelKey: AppConstants.koreanLanguageText,
    name: 'Korean',
    flag: '🇰🇷',
  ),
  LanguageOption(
    id: 'af_za',
    labelKey: AppConstants.afrikaansLanguageText,
    name: 'Afrikaans',
    flag: '🇿🇦',
  ),
  LanguageOption(
    id: 'pt_br',
    labelKey: AppConstants.portugueseBrazilLanguageText,
    name: 'Portuguese (Brazil)',
    flag: '🇧🇷',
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
