import 'package:flutter/material.dart';

import '../models/note.dart';
import '../state/notes_controller.dart';
import 'note_edit_screen.dart';

/// Главный экран: список заметок, поиск и кнопка «плюс».
class NotesListScreen extends StatefulWidget {
  const NotesListScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
  });

  final NotesController controller;
  final VoidCallback? onToggleTheme;

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (!widget.controller.loaded) {
      widget.controller.load();
    }
  }

  Future<void> _openEditor([Note? note]) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteEditScreen(
          note: note,
          onSave: (title, body) async {
            if (note == null) {
              await widget.controller.add(title, body);
            } else {
              await widget.controller.update(note.copyWith(title: title, body: body));
            }
          },
          onDelete: note == null ? null : () => widget.controller.remove(note.id),
        ),
      ),
    );
    if (result == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заметки'),
        actions: [
          if (widget.onToggleTheme != null)
            IconButton(
              tooltip: 'Сменить тему',
              icon: const Icon(Icons.dark_mode_outlined),
              onPressed: widget.onToggleTheme,
            ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final notes = widget.controller.search(_query);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Поиск по заметкам',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? Center(
                        child: Text(
                          _query.isEmpty ? 'Пока нет заметок' : 'Ничего не найдено',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: notes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return Card(
                            child: ListTile(
                              title: Text(
                                note.title.isEmpty ? 'Без названия' : note.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                note.body.isEmpty ? 'Пустая заметка' : note.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _openEditor(note),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Новая заметка',
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
