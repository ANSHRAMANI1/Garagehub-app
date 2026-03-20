import 'package:garage_hub/infrastructure/lang/en.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TranslationService extends Translations {
  static Locale? get locale =>
      const Locale('en', 'US');
  static Locale fallbackLocale =  const Locale('en', 'US');

  static final langs = [
    'English',
    'Korean',
  ];
  static final locales = [
    const Locale('en', 'US'),
  ];

  @override
  Map<String, Map<String, String>> get keys => {
    'en': en,
    'en_US': en,
  };

}
