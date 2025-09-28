import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Singleton pattern for LanguageService
class LanguageService {
  static final LanguageService _instance = LanguageService._internal();
  static SharedPreferences? _prefs;

  factory LanguageService() => _instance;

  LanguageService._internal();

  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';

  // Initialize the service
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Supported languages with their details
  static final Map<String, LanguageModel> supportedLanguages = {
    'en': LanguageModel(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      flag: '🇬🇧',
    ),
    'hi': LanguageModel(
      code: 'hi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      flag: '🇮🇳',
    ),
    'ta': LanguageModel(
      code: 'ta',
      name: 'Tamil',
      nativeName: 'தமிழ்',
      flag: '🇮🇳',
    ),
    'te': LanguageModel(
      code: 'te',
      name: 'Telugu',
      nativeName: 'తెలుగు',
      flag: '🇮🇳',
    ),
    'pa': LanguageModel(
      code: 'pa',
      name: 'Punjabi',
      nativeName: 'ਪੰਜਾਬੀ',
      flag: '🇮🇳',
    ),
    'mr': LanguageModel(
      code: 'mr',
      name: 'Marathi',
      nativeName: 'मराठी',
      flag: '🇮🇳',
    ),
    'ml': LanguageModel(
      code: 'ml',
      name: 'Malayalam',
      nativeName: 'മലയാളം',
      flag: '🇮🇳',
    ),
  };

  /// Get current language code
  static String getCurrentLanguage() {
    try {
      return _prefs?.getString(_languageKey) ?? _defaultLanguage;
    } catch (e) {
      return _defaultLanguage;
    }
  }

  /// Save selected language
  static Future<void> setLanguage(String languageCode) async {
    try {
      await _prefs?.setString(_languageKey, languageCode);
    } catch (e) {
      debugPrint('Error saving language: $e');
    }
  }

  /// Get current language model
  static LanguageModel getCurrentLanguageModel() {
    final code = getCurrentLanguage();
    return supportedLanguages[code] ?? supportedLanguages[_defaultLanguage]!;
  }

  /// Get locale from language code
  static Locale getLocaleFromCode(String code) {
    return Locale(code);
  }

  /// Get current locale
  static Locale get currentLocale {
    return Locale(getCurrentLanguage());
  }

  /// Get all supported locales
  static List<Locale> get supportedLocales {
    return supportedLanguages.keys.map((code) => Locale(code)).toList();
  }
}

class LanguageModel {
  final String code;
  final String name;
  final String nativeName;
  final String flag;

  const LanguageModel({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
  });

  @override
  String toString() => '$flag $nativeName';
}
