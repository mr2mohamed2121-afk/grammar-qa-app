import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationProvider extends InheritedWidget {
  const LocalizationProvider({required this.service, required super.child, super.key});

  final LocalizationService service;

  @override
  bool updateShouldNotify(LocalizationProvider oldWidget) => service != oldWidget.service;
}

@lazySingleton
class LocalizationService {
  LocalizationService(this._prefs);

  /// Singleton instance - assign once at startup from main.dart
  static LocalizationService? instance;
  final SharedPreferences _prefs;
  Locale _currentLocale = const Locale('ar', 'EG');
  Map<String, String> _localizedStrings = {};

  bool _isInitialized = false;

  Locale get currentLocale => _currentLocale;

  bool get isArabic => _currentLocale.languageCode == 'ar';

  bool get isEnglish => _currentLocale.languageCode == 'en';

  List<Locale> get supportedLocales => const [Locale('ar', 'EG'), Locale('en', 'US')];

  TextDirection get textDirection => isArabic ? TextDirection.rtl : TextDirection.ltr;

  /// Call this once after construction to load saved locale
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    await _loadSavedLocale();
    _isInitialized = true;
  }

  Future<void> loadTranslations() async {
    final jsonString = await rootBundle.loadString('assets/lang/${_currentLocale.languageCode}.json');
    final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
    _localizedStrings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<void> setLocale(Locale locale) async {
    _currentLocale = locale;
    await _prefs.setString('app_locale', '${locale.languageCode}_${locale.countryCode ?? ''}');
    await loadTranslations();
  }

  String translate(String key) => _localizedStrings[key] ?? key;

  String translateWithParams(String key, Map<String, String> params) {
    var translation = translate(key);
    params.forEach((paramKey, paramValue) {
      translation = translation.replaceAll('{$paramKey}', paramValue);
    });
    return translation;
  }

  Future<void> _loadSavedLocale() async {
    final savedLocale = _prefs.getString('app_locale');
    if (savedLocale != null) {
      final parts = savedLocale.split('_');
      _currentLocale = Locale(parts[0], parts.length > 1 ? parts[1] : '');
    }
    await loadTranslations();
  }

  static LocalizationService of(BuildContext context) {
    if (instance != null) {
      return instance!;
    }
    final provider = context.findAncestorWidgetOfExactType<LocalizationProvider>();
    if (provider != null) {
      return provider.service;
    }
    throw FlutterError(
      'LocalizationService not found.\n'
      '1. Register it with GetIt/injectable\n'
      '2. Wrap your app with LocalizationProvider\n'
      '3. Or assign LocalizationService.instance at startup',
    );
  }
}

extension LocalizationExtension on BuildContext {
  String tr(String key) => LocalizationService.of(this).translate(key);
}
