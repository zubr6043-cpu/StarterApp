import 'package:flutter/foundation.dart';

import '../data/notes_repository.dart';
import '../models/note.dart';

/// Состояние списка заметок: загрузка, добавление, правка, удаление, поиск.
class NotesController extends ChangeNotifier {
  NotesController(this._repo);

  final NotesRepository _repo;
  final List<Note> _notes = [];
  bool _loaded = false;

  List<Note> get notes => List.unmodifiable(_notes);
  bool get loaded => _loaded;

  Future<void> load() async {
    final loadedNotes = await _repo.load();
    _notes
      ..clear()
      ..addAll(loadedNotes);
    _sort();
    _loaded = true;
    notifyListeners();
  }

  Future<Note> add(String title, String body) async {
    final note = Note(
      id: _newId(),
      title: title.trim(),
      body: body.trim(),
      updatedAt: DateTime.now(),
    );
    _notes.insert(0, note);
    await _persist();
    return note;
  }

  Future<void> update(Note note) async {
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index < 0) return;
    _notes[index] = note.copyWith(updatedAt: DateTime.now());
    _sort();
    await _persist();
  }

  Future<void> remove(String id) async {
    _notes.removeWhere((note) => note.id == id);
    await _persist();
  }

  Note? findById(String id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  /// Поиск без учёта регистра: ищем и в заголовке, и в тексте.
  List<Note> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return notes;
    return _notes
        .where((note) =>
            note.title.toLowerCase().contains(q) ||
            note.body.toLowerCase().contains(q))
        .toList();
  }

  void _sort() {
    _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> _persist() async {
    await _repo.save(_notes);
    notifyListeners();
  }

  String _newId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }
}
