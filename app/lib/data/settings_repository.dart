import 'dart:convert';
import 'dart:io';

/// Настройки приложения: одна строка JSON в файле рядом с заметками.
/// Пока единственная настройка — тёмная тема.
class SettingsRepository {
  SettingsRepository(this.file);

  final File file;

  Future<Map<String, dynamic>> load() async {
    try {
      if (!await file.exists()) return {};
      final text = await file.readAsString();
      if (text.trim().isEmpty) return {};
      final data = jsonDecode(text);
      if (data is Map) return Map<String, dynamic>.from(data);
      return {};
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, dynamic> settings) async {
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }
    await file.writeAsString(jsonEncode(settings), flush: true);
  }
}
