import 'dart:convert';
import 'dart:io';

import '../models/note.dart';

/// Хранилище заметок: один JSON-файл в папке приложения.
/// Интернет не нужен: всё лежит на телефоне и читается после перезапуска.
class NotesRepository {
  NotesRepository(this.file);

  final File file;

  Future<List<Note>> load() async {
    try {
      if (!await file.exists()) return [];
      final text = await file.readAsString();
      if (text.trim().isEmpty) return [];
      final data = jsonDecode(text);
      if (data is! List) return [];
      return data
          .whereType<Map>()
          .map((item) => Note.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      // Битый файл не должен ронять приложение: считаем, что заметок нет.
      return [];
    }
  }

  Future<void> save(List<Note> notes) async {
    final data = notes.map((note) => note.toJson()).toList();
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }
    await file.writeAsString(jsonEncode(data), flush: true);
  }
}
