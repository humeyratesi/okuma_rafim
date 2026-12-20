import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  ThemeService._();

  static final ThemeService instance = ThemeService._();

  static const String _temaAnahtari = 'koyu_tema';

  bool _koyuTemaAktif = false;

  bool get koyuTemaAktif => _koyuTemaAktif;

  // Kayıtlı tema tercihini yükler.
  Future<void> yukle() async {
    final prefs = await SharedPreferences.getInstance();

    _koyuTemaAktif = prefs.getBool(_temaAnahtari) ?? false;

    notifyListeners();
  }

  // Tema tercihini değiştirir ve kaydeder.
  Future<void> temaDegistir(bool yeniDeger) async {
    _koyuTemaAktif = yeniDeger;

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_temaAnahtari, yeniDeger);
  }
}
