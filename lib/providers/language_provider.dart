import 'package:flutter/foundation.dart';
import '../services/language_service.dart';

class LanguageProvider with ChangeNotifier {
  final LanguageService _languageService = LanguageService();
  String _currentLanguage = 'en';

  LanguageProvider() {
    _initializeLanguage();
  }

  Future<void> _initializeLanguage() async {
    _currentLanguage = await _languageService.getLanguage();
    notifyListeners();
  }

  String get currentLanguage => _currentLanguage;

  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    await _languageService.setLanguage(language);
    notifyListeners();
  }

  bool isMarathi() => _currentLanguage == 'mr';
}
