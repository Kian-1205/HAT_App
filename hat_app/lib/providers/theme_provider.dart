import 'package:flutter/material.dart';
import '../data/services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  late bool _isDarkMode;

  ThemeProvider(this._storage) {
    _isDarkMode = _storage.getDarkMode();
  }

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _storage.setDarkMode(_isDarkMode);
    notifyListeners();
  }
}
