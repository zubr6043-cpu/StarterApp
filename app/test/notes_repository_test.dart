import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/data/notes_repository.dart';
import 'package:notes_app/models/note.dart';

void main() {
  late Directory dir;
  late NotesRepository repo;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('notes_test_');
    repo = NotesRepository(File('${dir.path}/notes.json'));
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('новый файл — пустой список', () async {
    expect(await repo.load(), isEmpty);
  });

  test('заметки сохраняются и читаются после перезапуска', () async {
    final note = Note(
      id: '1',
      title: 'Заметка',
      body: 'Текст заметки',
      updatedAt: DateTime(2026, 1, 1),
    );
    await repo.save([note]);

    final fresh = NotesRepository(File('${dir.path}/notes.json'));
    final loaded = await fresh.load();
    expect(loaded, hasLength(1));
    expect(loaded.first.title, 'Заметка');
  });

  test('битый файл не роняет приложение — список пустой', () async {
    final file = File('${dir.path}/notes.json');
    await file.writeAsString('это не json');
    expect(await repo.load(), isEmpty);
  });
}
