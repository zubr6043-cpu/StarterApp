import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/models/note.dart';

void main() {
  test('заметка переживает сохранение и чтение без потерь', () {
    final note = Note(
      id: '1',
      title: 'Купить хлеб',
      body: 'И молоко',
      updatedAt: DateTime(2026, 1, 2, 3, 4, 5),
    );
    final restored = Note.fromJson(note.toJson());
    expect(restored.id, note.id);
    expect(restored.title, note.title);
    expect(restored.body, note.body);
    expect(restored.updatedAt, note.updatedAt);
  });

  test('пустая заметка определяется по обоим полям', () {
    final empty = Note(id: '1', title: '  ', body: ' ', updatedAt: DateTime(2026));
    final filled = Note(id: '2', title: 'Дело', body: '', updatedAt: DateTime(2026));
    expect(empty.isEmpty, isTrue);
    expect(filled.isEmpty, isFalse);
  });

  test('copyWith меняет только переданные поля', () {
    final note = Note(id: '1', title: 'Старое', body: 'Текст', updatedAt: DateTime(2026));
    final changed = note.copyWith(title: 'Новое');
    expect(changed.title, 'Новое');
    expect(changed.body, 'Текст');
    expect(changed.id, '1');
  });
}
