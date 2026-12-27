import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

/// Тёмная тема: значение хранится в файле настроек и живёт после перезапуска.
class SettingsController extends ChangeNotifier {
  SettingsController(this._repo);

  final SettingsRepository _repo;
  bool _darkMode = false;

  bool get darkMode => _darkMode;

  Future<void> load() async {
    final data = await _repo.load();
    _darkMode = data['darkMode'] == true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await _repo.save({'darkMode': _darkMode});
    notifyListeners();
  }
}
