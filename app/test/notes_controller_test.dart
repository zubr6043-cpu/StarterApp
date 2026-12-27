import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/data/notes_repository.dart';
import 'package:notes_app/state/notes_controller.dart';

void main() {
  late Directory dir;
  late NotesController controller;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('notes_controller_test_');
    controller = NotesController(NotesRepository(File('${dir.path}/notes.json')));
    await controller.load();
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('добавленная заметка появляется в списке и сохраняется', () async {
    await controller.add('Первая', 'Текст');
    expect(controller.notes, hasLength(1));
    expect(controller.notes.first.title, 'Первая');

    final second = NotesController(NotesRepository(File('${dir.path}/notes.json')));
    await second.load();
    expect(second.notes, hasLength(1));
  });

  test('правка меняет заголовок и текст, удаление убирает заметку', () async {
    final note = await controller.add('Было', 'Текст');
    await controller.update(note.copyWith(title: 'Стало', body: 'Новый текст'));
    expect(controller.notes.first.title, 'Стало');
    expect(controller.notes.first.body, 'Новый текст');

    await controller.remove(note.id);
    expect(controller.notes, isEmpty);
  });

  test('поиск идёт по заголовку и тексту без учёта регистра', () async {
    await controller.add('Купить хлеб', 'Белый');
    await controller.add('Позвонить маме', 'Вечером');
    expect(controller.search('ХЛЕБ'), hasLength(1));
    expect(controller.search('вечер'), hasLength(1));
    expect(controller.search(''), hasLength(2));
  });
}
