import 'package:flutter/material.dart';
import '../theme/faculty_theme.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  ThemeMode _themeMode = ThemeMode.light;
  String _languageCode = 'ro'; // 'ro' sau 'en'

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  String get languageCode => _languageCode;
  bool get isEnglish => _languageCode == 'en';

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  void setLanguage(String code) {
    if (_languageCode != code) {
      _languageCode = code;
      notifyListeners();
    }
  }

  String tr(String ro, String en) => _languageCode == 'en' ? en : ro;

  /// Culoarea principală adaptată la temă: Albastru pe Light, Portocaliu pe Dark
  Color accentColor(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark ? FacultyTheme.darkOrange : FacultyTheme.primaryNavy;
  }

  /// Culoarea textului/iconițelor pe butonul principal
  Color onAccentColor(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark ? const Color(0xFF141414) : Colors.white;
  }

  /// Traduce numele categoriilor standard pentru afișare (în Firestore rămân salvate în RO)
  String translateCategory(String category) {
    if (_languageCode != 'en') return category;
    switch (category) {
      case 'Toate':
        return 'All';
      case 'Șah':
        return 'Chess';
      case 'Boardgames':
        return 'Boardgames';
      case 'Workshop':
        return 'Workshop';
      case 'Conferințe':
        return 'Conferences';
      case 'Turnee':
        return 'Tournaments';
      case 'Sport':
        return 'Sports';
      case 'Petreceri':
        return 'Parties';
      case 'Voluntariat':
        return 'Volunteering';
      case 'Cultură & Artă':
        return 'Culture & Art';
      case 'Altele':
        return 'Other';
      default:
        return category;
    }
  }
}