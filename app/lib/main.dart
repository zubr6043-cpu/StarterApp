import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'data/notes_repository.dart';
import 'data/settings_repository.dart';
import 'screens/notes_list_screen.dart';
import 'state/notes_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  final notes = NotesController(NotesRepository(File('${dir.path}/notes.json')));
  final settings =
      SettingsController(SettingsRepository(File('${dir.path}/settings.json')));
  await settings.load();
  runApp(NotesApp(notes: notes, settings: settings));
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.notes, required this.settings});

  final NotesController notes;
  final SettingsController settings;

  static const _seed = Color(0xFF4F46E5);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Мои заметки',
          debugShowCheckedModeBanner: false,
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: _seed),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: _seed,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: NotesListScreen(
            controller: notes,
            onToggleTheme: () => settings.setDarkMode(!settings.darkMode),
          ),
        );
      },
    );
  }
}
