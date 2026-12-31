import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/app/app.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/sound.dart';
import 'package:xylophone/providers/animation_settings_provider.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/locale_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/providers/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Aparece junto a las licencias de los paquetes, en "Acerca de".
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/Saira-OFL.txt');
    yield LicenseEntryWithLineBreaks(['Saira'], license);
  });
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Sin await: la interfaz no espera a que carguen los sonidos.
  // De grave a aguda: las primeras están en todos los rangos.
  unawaited(Sound.preload(noteList.reversed.map((note) => note.sound)));
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NotesProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AnimationSettingsProvider()),
        ChangeNotifierProvider(create: (_) => FeedbackSettingsProvider()),
        Provider(
          create: (context) => NotePlayer(context.read<FeedbackSettingsProvider>()),
          dispose: (_, player) => player.dispose(),
        ),
        ChangeNotifierProvider(
          create: (context) => MelodyProvider(
            context.read<NotePlayer>(),
            context.read<NotesProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => LessonProvider(
            context.read<NotePlayer>(),
            context.read<NotesProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => FallingNotesProvider(
            context.read<NotePlayer>(),
            context.read<NotesProvider>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => NoteNamingProvider()),
      ],
      child: const App(),
    ),
  );
}
