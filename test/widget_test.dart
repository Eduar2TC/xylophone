import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xylophone/app/app.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/haptics.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/helpers/result_image.dart';
import 'package:xylophone/core/helpers/sharing.dart';
import 'package:xylophone/core/helpers/star_records.dart';
import 'package:xylophone/providers/animation_settings_provider.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/locale_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/providers/theme_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/lesson_highlight.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melodies_hint.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/star_rating.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/bar_vibration.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/touch_effects.dart';

/// Vibraciones pedidas al dispositivo desde el último [pumpApp].
final vibrations = <Object?>[];

Future<void> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  bool hasVibrator = true,
}) async {
  vibrations.clear();
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(Haptics.channel, (call) async {
    if (call.method == 'isAvailable') return hasVibrator;
    vibrations.add(call.arguments);
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(Haptics.channel, null));
  SharedPreferences.setMockInitialValues(prefs);
  await PrefsHelper.init();
  await tester.pumpWidget(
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
  await tester.pumpAndSettle();
}

/// Cambia el tamaño real de la pantalla, también el que ve MediaQuery.
void setScreenSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Elige en el menú el modo con [modeIcon] y la melodía [name].
Future<void> chooseMelody(
  WidgetTester tester,
  IconData modeIcon,
  String name,
) async {
  await tester.tap(find.byIcon(Icons.queue_music));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(modeIcon));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(name));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  // El modo ya ha empezado: solo se espera a que se cierre el diálogo.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

T read<T>(WidgetTester tester) =>
    tester.element(find.byType(App)).read<T>();

TouchEffectsState effectsOf(WidgetTester tester) =>
    tester.state(find.byType(TouchEffects));

void main() {
  final notes = find.byType(NoteButton);
  final add = find.byIcon(Icons.add);
  final remove = find.byIcon(Icons.remove);

  testWidgets('una nota añadida durante su salida sigue visible',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(remove);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(notes, findsNWidgets(8));

    // Quitar, añadir y quitar otra vez termina sin las notas.
    await tester.tap(remove);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(add);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(notes, findsNWidgets(5));
  });

  testWidgets('la etiqueta flotante no captura los toques', (tester) async {
    await pumpApp(tester);
    final position = tester.getCenter(notes.at(3));
    await tester.tapAt(position);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // La letra sale del punto tocado, así que aún está encima.
    await tester.tapAt(position);
    await tester.pump();
    expect(effectsOf(tester).activeLabels, hasLength(2));
    await tester.pumpAndSettle();
  });

  testWidgets('arrastrar varios dedos no acumula letras ni reconstruye widgets',
      (tester) async {
    await pumpApp(tester, prefs: {
      'note_range': 'thirteen',
      MelodiesHint.timesKey: MelodiesHint.maxTimes,
    });
    final top = tester.getCenter(notes.first);
    final bottom = Offset(top.dx, tester.getCenter(notes.last).dy);
    final fingers = [for (int i = 0; i < 5; i++) await tester.startGesture(top)];
    await tester.pump();

    var rebuilds = 0;
    debugOnRebuildDirtyWidget = (_, _) => rebuilds++;
    for (int i = 0; i < 10; i++) {
      for (final finger in fingers) {
        await finger.moveTo(i.isEven ? bottom : top);
      }
      await tester.pump(const Duration(milliseconds: 16));
      expect(effectsOf(tester).activeLabels.length,
          lessThanOrEqualTo(TouchEffects.maxLabels));
    }
    debugOnRebuildDirtyWidget = null;
    // Los efectos y la vibración solo se vuelven a pintar.
    expect(rebuilds, 0);

    for (final finger in fingers) {
      await finger.up();
    }
    await tester.pumpAndSettle();
    expect(effectsOf(tester).activeLabels, isEmpty);
    expect(effectsOf(tester).activeBursts, 0);
  });

  testWidgets('restablecer colores no cambia el número de notas',
      (tester) async {
    await pumpApp(tester);
    final provider = read<NotesProvider>(tester);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    final original = provider.notes.first.color;
    await provider.updateNoteColor(5, Colors.black);

    await provider.resetColors();
    await tester.pumpAndSettle();
    expect(provider.notes.first.color, original);
    expect(notes, findsNWidgets(5));
    expect((await PrefsHelper.prefs).getInt('note_color_sound_5'), isNull);
  });

  testWidgets('el tema system sigue el brillo del dispositivo', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await pumpApp(tester);
    Brightness brightness() => Theme.of(tester.element(notes.first)).brightness;

    final provider = read<ThemeProvider>(tester);
    await provider.setTheme(AppTheme.system);
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);

    await provider.setTheme(AppTheme.light);
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
  });

  testWidgets('el ajuste de vibración funciona y se guarda',
      (tester) async {
    await pumpApp(tester, prefs: {'haptic_enabled': true});
    await tester.tap(notes.first);
    await tester.pumpAndSettle();
    expect(vibrations, ['soft']);

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    final toggle = find.descendant(
      of: find.widgetWithText(ListTile, 'Vibrate on touch'),
      matching: find.byType(Switch),
    );
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(toggle).value, isFalse);
    final prefs = await PrefsHelper.prefs;
    expect(prefs.getBool('haptic_enabled'), isFalse);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(notes.first);
    await tester.pumpAndSettle();
    expect(vibrations, ['soft']);
  });

  testWidgets('la vibración viene apagada y es más leve al deslizar',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(notes.first);
    await tester.pumpAndSettle();
    expect(vibrations, isEmpty);

    await read<FeedbackSettingsProvider>(tester).setHapticEnabled(true);
    final gesture = await tester.startGesture(tester.getCenter(notes.at(0)));
    await gesture.moveTo(tester.getCenter(notes.at(2)));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(vibrations, ['soft', 'faint', 'faint']);
  });

  testWidgets('oculta el ajuste si el dispositivo no puede vibrar',
      (tester) async {
    await pumpApp(tester, hasVibrator: false);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Animations'), findsOneWidget);
    expect(find.text('Functionality'), findsNothing);
    expect(find.text('Vibrate on touch'), findsNothing);
  });

  testWidgets('la interfaz se muestra en español', (tester) async {
    await pumpApp(tester);
    await read<LocaleProvider>(tester).setLocale(const Locale('es'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Más notas'), findsOneWidget);
    expect(find.byTooltip('Menos notas'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<AppTheme>));
    await tester.pumpAndSettle();
    for (final name in ['Sistema', 'Claro', 'Oscuro', 'Océano', 'Carbón']) {
      expect(find.text(name), findsWidgets);
    }
    await tester.tap(find.text('Carbón').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('C').first);
    await tester.pumpAndSettle();
    expect(find.text('Elige color para la nota C'), findsOneWidget);
  });

  testWidgets('usa el idioma del dispositivo hasta que se elige otro',
      (tester) async {
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.localesTestValue = const [Locale('es', 'MX')];
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Configuración'), findsOneWidget);

    final language = find.text('Idioma');
    await tester.scrollUntilVisible(language, 100,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(language);
    await tester.pumpAndSettle();
    expect(
      tester.widget<RadioGroup<Locale>>(find.byType(RadioGroup<Locale>)).groupValue,
      const Locale('es'),
    );
    await tester.tap(find.text('Inglés'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect((await PrefsHelper.prefs).getString('selected_locale'), 'en');
  });

  testWidgets('usa inglés si el idioma del dispositivo no está disponible',
      (tester) async {
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('cambia los nombres a Do, Re, Mi y lo guarda', (tester) async {
    await pumpApp(tester);
    expect(find.text('G'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<NoteNaming>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Do, Re, Mi').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sol'));
    await tester.pumpAndSettle();
    expect(find.text('Choose color for note Sol'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    for (final name in ['Re', 'Mi', 'Fa', 'Sol', 'La', 'Si']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Do'), findsNWidgets(2));

    // La etiqueta flotante usa el mismo nombre.
    await tester.tap(find.text('Sol'));
    await tester.pump();
    expect(effectsOf(tester).activeLabels, ['Sol']);
    await tester.pumpAndSettle();

    // Un provider nuevo recupera el valor guardado.
    final reloaded = NoteNamingProvider();
    addTearDown(reloaded.dispose);
    await tester.pump();
    expect(reloaded.naming, NoteNaming.latin);
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets('los nombres latinos caben en $size', (tester) async {
      setScreenSize(tester, size);
      await pumpApp(tester);
      await read<NoteNamingProvider>(tester).setNaming(NoteNaming.latin);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final note = find.ancestor(of: find.text('Sol'), matching: notes);
      final noteRect = tester.getRect(note);
      final textRect = tester.getRect(find.text('Sol'));
      expect(textRect.top, greaterThanOrEqualTo(noteRect.top));
      expect(textRect.bottom, lessThanOrEqualTo(noteRect.bottom));
    });
  }

  group('arrastrar para tocar', () {
    /// Registra las notas que suenan, de la más aguda (8) a la más grave (1).
    List<int> recordPlayed(WidgetTester tester) {
      final played = <int>[];
      final subscription =
          read<NotePlayer>(tester).played.listen((e) => played.add(e.sound));
      addTearDown(subscription.cancel);
      return played;
    }

    testWidgets('toca cada nota al entrar en ella', (tester) async {
      await pumpApp(tester);
      final played = recordPlayed(tester);
      final gesture = await tester.startGesture(tester.getCenter(notes.at(0)));
      expect(played, [8]);

      // Moverse dentro de la misma nota no la repite.
      await gesture.moveBy(const Offset(5, 0));
      expect(played, [8]);

      await gesture.moveTo(tester.getCenter(notes.at(1)));
      await gesture.moveTo(tester.getCenter(notes.at(0)));
      expect(played, [8, 7, 8]);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('un deslizamiento rápido no se salta notas', (tester) async {
      await pumpApp(tester);
      final played = recordPlayed(tester);
      final x = tester.getCenter(notes.first).dx;
      final gesture =
          await tester.startGesture(Offset(x, tester.getCenter(notes.first).dy));
      await gesture.moveTo(Offset(x, tester.getCenter(notes.last).dy));
      await gesture.up();
      expect(played, [8, 7, 6, 5, 4, 3, 2, 1]);
      await tester.pumpAndSettle();
    });

    testWidgets('sigue varios dedos por separado', (tester) async {
      await pumpApp(tester);
      final played = recordPlayed(tester);
      final first =
          await tester.startGesture(tester.getCenter(notes.at(0)), pointer: 1);
      final second =
          await tester.startGesture(tester.getCenter(notes.at(4)), pointer: 2);
      await first.moveTo(tester.getCenter(notes.at(1)));
      await second.moveTo(tester.getCenter(notes.at(5)));
      await first.up();
      await second.up();
      expect(played, [8, 4, 7, 3]);
      await tester.pumpAndSettle();
    });

    testWidgets('una nota que está saliendo no suena', (tester) async {
      await pumpApp(tester);
      final played = recordPlayed(tester);
      final position = tester.getCenter(notes.first);
      await tester.tap(remove);
      await tester.pump();
      await tester.tapAt(position);
      expect(played, isEmpty);
      await tester.pumpAndSettle();
    });

    testWidgets('abrir la configuración no toca ninguna nota', (tester) async {
      await pumpApp(tester);
      final played = recordPlayed(tester);
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      expect(played, isEmpty);
    });
  });

  testWidgets('tocar una nota desde el código muestra sus animaciones',
      (tester) async {
    await pumpApp(tester);
    read<NotePlayer>(tester).play(5);
    await tester.pump();
    expect(effectsOf(tester).activeLabels, ['G']);
    await tester.pumpAndSettle();
  });

  testWidgets('un lector de pantalla puede tocar las notas', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    tester.semantics.tap(find.semantics.byLabel('G'));
    await tester.pump();
    expect(effectsOf(tester).activeLabels, ['G']);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  group('melodías', () {
    Future<void> choose(WidgetTester tester, String name) =>
        chooseMelody(tester, Icons.play_arrow, name);

    test('todas caben en las 8 notas básicas', () {
      final sounds = NoteRange.eight.notes.map((note) => note.sound).toSet();
      for (final melody in Melody.values) {
        expect(sounds, containsAll(melody.notes.map((n) => n.sound).toSet()),
            reason: melody.name);
      }
    });

    testWidgets('el menú permite elegir cualquier melodía en horizontal',
        (tester) async {
      setScreenSize(tester, const Size(640, 360));
      await pumpApp(tester);
      for (final (name, melody) in const [
        ('Mary Had a Little Lamb', Melody.mary),
        ('Twinkle Twinkle Little Star', Melody.twinkle),
        ('Frère Jacques', Melody.frereJacques),
        ('Ode to Joy', Melody.odeToJoy),
        ('Jingle Bells', Melody.jingleBells),
        ('La Cucaracha', Melody.cucaracha),
      ]) {
        await choose(tester, name);
        expect(read<MelodyProvider>(tester).current, melody);
        await tester.tap(find.byIcon(Icons.stop_circle_outlined));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('toca la melodía completa con su ritmo y sin vibrar',
        (tester) async {
      await pumpApp(tester, prefs: {'haptic_enabled': true});
      final melodies = read<MelodyProvider>(tester);
      final played = <int>[];
      final subscription =
          read<NotePlayer>(tester).played.listen((e) => played.add(e.sound));
      addTearDown(subscription.cancel);

      melodies.play(Melody.twinkle);
      expect(played, [1]);
      await tester.pump(const Duration(milliseconds: 449));
      expect(played, [1]);
      await tester.pump(const Duration(milliseconds: 1));
      expect(played, [1, 1]);

      for (int i = 0; melodies.isPlaying && i < 100; i++) {
        await tester.pump(Melody.twinkle.beat);
      }
      expect(played, Melody.twinkle.notes.map((note) => note.sound));
      expect(vibrations, isEmpty);
      await tester.pumpAndSettle();
    });

    testWidgets('se elige en el menú y se detiene con el botón', (tester) async {
      await pumpApp(tester);
      await choose(tester, 'La Cucaracha');
      expect(read<MelodyProvider>(tester).current, Melody.cucaracha);

      await tester.tap(find.byIcon(Icons.stop_circle_outlined));
      await tester.pumpAndSettle();
      expect(read<MelodyProvider>(tester).isPlaying, isFalse);
      expect(find.byIcon(Icons.queue_music), findsOneWidget);
    });

    testWidgets('se detiene al abrir la configuración', (tester) async {
      await pumpApp(tester);
      await choose(tester, 'La Cucaracha');
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      expect(read<MelodyProvider>(tester).isPlaying, isFalse);
    });

    testWidgets('se detiene al pasar a segundo plano', (tester) async {
      await pumpApp(tester);
      await choose(tester, 'La Cucaracha');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(read<MelodyProvider>(tester).isPlaying, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    });

    for (final size in const [Size(360, 640), Size(640, 360)]) {
      testWidgets('los botones no tapan ninguna nota en $size', (tester) async {
        setScreenSize(tester, size);
        await pumpApp(tester);
        for (final icon in [Icons.settings, Icons.queue_music]) {
          final button = tester.getRect(
            find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton)),
          );
          for (int i = 0; i < 8; i++) {
            expect(button.overlaps(tester.getRect(find.descendant(of: notes.at(i), matching: find.byType(VibratingBar)))), isFalse);
          }
        }
      });
    }
  });

  group('pista del botón de melodías', () {
    final hint = find.text('Learn songs and play');

    Future<void> playNotes(WidgetTester tester, int count) async {
      for (int i = 0; i < count; i++) {
        await tester.tap(notes.at(i % 8));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<int?> savedTimes() async =>
        (await SharedPreferences.getInstance()).getInt(MelodiesHint.timesKey);

    testWidgets('sale en la primera pausa después de unas notas',
        (tester) async {
      await pumpApp(tester);
      await playNotes(tester, MelodiesHint.notesBefore - 1);
      await tester.pump(MelodiesHint.pause);
      expect(hint, findsNothing);

      // Mientras se sigue tocando no aparece.
      await playNotes(tester, 40);
      expect(hint, findsNothing);
      await tester.pump(MelodiesHint.pause);
      await tester.pump();
      expect(hint, findsOneWidget);
      expect(await savedTimes(), 1);

      await tester.pump(MelodiesHint.duration);
      await tester.pumpAndSettle();
      expect(hint, findsNothing);

      // Solo una vez cada vez que se abre la app.
      await playNotes(tester, MelodiesHint.notesBefore);
      await tester.pump(MelodiesHint.pause);
      await tester.pumpAndSettle();
      expect(hint, findsNothing);
    });

    testWidgets('deja de salir tras varias veces', (tester) async {
      await pumpApp(tester,
          prefs: {MelodiesHint.timesKey: MelodiesHint.maxTimes});
      await playNotes(tester, MelodiesHint.notesBefore);
      await tester.pump(MelodiesHint.pause);
      await tester.pump();
      expect(hint, findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('desaparece para siempre al tocar el botón', (tester) async {
      await pumpApp(tester);
      await playNotes(tester, MelodiesHint.notesBefore);
      await tester.pump(MelodiesHint.pause);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.queue_music));
      await tester.pumpAndSettle();
      expect(hint, findsNothing);
      expect(find.text('Follow the light'), findsOneWidget);
      expect(await savedTimes(), MelodiesHint.maxTimes);
    });

    testWidgets('no sale si ya se usó el botón', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byIcon(Icons.queue_music));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await playNotes(tester, MelodiesHint.notesBefore);
      await tester.pump(MelodiesHint.pause);
      await tester.pump();
      expect(hint, findsNothing);
      await tester.pumpAndSettle();
    });

    // Con la letra de verdad, para que la pista tenga su tamaño real.
    setUpAll(() => (FontLoader('Saira')
          ..addFont(rootBundle.load('assets/fonts/Saira-Bold.ttf')))
        .load());

    for (final (range, size) in [
      for (final range in NoteRange.values)
        for (final size in const [Size(360, 640), Size(640, 360)]) (range, size),
    ]) {
      testWidgets('no tapa las ${range.count} notas en $size', (tester) async {
        setScreenSize(tester, size);
        await pumpApp(tester,
            prefs: {'note_range': range.name, 'selected_locale': 'es'});
        final bars = find.byType(VibratingBar);
        for (int i = 0; i < MelodiesHint.notesBefore; i++) {
          await tester.tap(bars.last);
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pump(MelodiesHint.pause);
        await tester.pump();
        final bubble = tester.getRect(find.ancestor(
          of: find.text('Aprende canciones y juega'),
          matching: find.byType(FadeTransition),
        ).first);
        expect(tester.takeException(), isNull);
        for (int i = 0; i < range.count; i++) {
          expect(bubble.overlaps(tester.getRect(bars.at(i))), isFalse,
              reason: 'barra $i: ${tester.getRect(bars.at(i))}, $bubble');
        }
        await tester.pumpAndSettle();
      });
    }
  });

  group('ajustes de animación y vibración', () {
    Future<void> toggle(WidgetTester tester, String label) async {
      final control = find.descendant(
        of: find.widgetWithText(ListTile, label),
        matching: find.byType(Switch),
      );
      await tester.scrollUntilVisible(control, 100,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      final before = tester.widget<Switch>(control).value;
      await tester.tap(control);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(control).value, !before);
    }

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
    }

    Future<void> closeSettings(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }

    /// Toca una nota y devuelve qué efectos aparecen.
    Future<({bool label, bool sparks, bool shake})> tapEffects(
        WidgetTester tester) async {
      await tester.tap(notes.at(3));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final label = effectsOf(tester).activeLabels.isNotEmpty;
      final sparks = effectsOf(tester).activeBursts > 0;
      final shake = tester
          .widgetList<VibratingBar>(find.byType(VibratingBar))
          .any((bar) => bar.vibration.isActive);
      await tester.pumpAndSettle();
      return (label: label, sparks: sparks, shake: shake);
    }

    testWidgets('cada switch activa y desactiva solo su animación',
        (tester) async {
      await pumpApp(tester);
      expect(await tapEffects(tester), (label: true, sparks: true, shake: true));

      const switches = {
        'Overlay label animation': (label: false, sparks: true, shake: true),
        'Particles': (label: true, sparks: false, shake: true),
        'Shake the note': (label: true, sparks: true, shake: false),
      };
      for (final MapEntry(key: name, value: expected) in switches.entries) {
        await openSettings(tester);
        await toggle(tester, name);
        await closeSettings(tester);
        expect(await tapEffects(tester), expected, reason: '$name apagado');

        await openSettings(tester);
        await toggle(tester, name);
        await closeSettings(tester);
        expect(await tapEffects(tester), (label: true, sparks: true, shake: true),
            reason: '$name encendido de nuevo');
      }
    });

    testWidgets('las animaciones apagadas siguen así al reabrir la app',
        (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      for (final name in ['Overlay label animation', 'Particles', 'Shake the note']) {
        await toggle(tester, name);
      }
      final reloaded = AnimationSettingsProvider();
      addTearDown(reloaded.dispose);
      await tester.pump();
      expect(reloaded.labelAnimationEnabled, isFalse);
      expect(reloaded.particlesEnabled, isFalse);
      expect(reloaded.vibrationAnimationEnabled, isFalse);
    });
  });

  group('seguir la luz', () {
    Finder noteFor(int sound) => find.byWidgetPredicate(
          (widget) => widget is NoteButton && widget.sound == sound,
        );

    double opacityOf(WidgetTester tester, int sound) => tester
        .widget<AnimatedOpacity>(find.descendant(
          of: noteFor(sound),
          matching: find.byType(AnimatedOpacity),
        ))
        .opacity;

    Future<void> startLesson(WidgetTester tester, String name) async {
      await chooseMelody(tester, Icons.lightbulb_outline, name);
      await tester.pumpAndSettle();
    }

    Future<void> playAll(WidgetTester tester, Melody melody) async {
      for (final note in melody.notes) {
        await tester.tap(noteFor(note.sound));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('solo avanza al tocar la nota iluminada', (tester) async {
      await pumpApp(tester);
      await startLesson(tester, 'Twinkle Twinkle Little Star');
      final lesson = read<LessonProvider>(tester);
      expect(lesson.targetSound, 1);
      expect(opacityOf(tester, 1), 1);
      expect(opacityOf(tester, 5), LessonHighlight.dimmedOpacity);

      await tester.tap(noteFor(5));
      await tester.pumpAndSettle();
      expect(lesson.step, 0);

      await tester.tap(noteFor(1));
      await tester.tap(noteFor(1));
      await tester.pumpAndSettle();
      expect(lesson.step, 2);
      expect(lesson.targetSound, 5);
      expect(opacityOf(tester, 5), 1);
      expect(opacityOf(tester, 1), LessonHighlight.dimmedOpacity);
    });

    testWidgets('al completarla se puede repetir o cerrar', (tester) async {
      await pumpApp(tester);
      await startLesson(tester, 'La Cucaracha');
      final lesson = read<LessonProvider>(tester);

      await playAll(tester, Melody.cucaracha);
      expect(find.text('You played La Cucaracha.'), findsOneWidget);
      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();
      expect(lesson.step, 0);
      expect(lesson.targetSound, 1);

      await playAll(tester, Melody.cucaracha);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(lesson.isActive, isFalse);
      expect(opacityOf(tester, 5), 1);
      expect(find.byIcon(Icons.queue_music), findsOneWidget);
    });

    testWidgets('amplía el xilófono solo si la melodía lo necesita',
        (tester) async {
      await pumpApp(tester, prefs: {'note_range': 'five'});
      await startLesson(tester, 'Ode to Joy');
      expect(notes, findsNWidgets(5));
      await tester.tap(find.byIcon(Icons.stop_circle_outlined));
      await tester.pumpAndSettle();

      await startLesson(tester, 'La Cucaracha');
      expect(notes, findsNWidgets(8));
      // Mientras se practica no se puede cambiar el número de notas.
      await tester.tap(remove);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(notes, findsNWidgets(8));

      await tester.tap(find.byIcon(Icons.stop_circle_outlined));
      await tester.pumpAndSettle();
      expect(read<LessonProvider>(tester).isActive, isFalse);
      expect(notes, findsNWidgets(5));
      expect((await PrefsHelper.prefs).getString('note_range'), 'five');
    });

    testWidgets('sigue donde estaba al volver de la configuración',
        (tester) async {
      await pumpApp(tester);
      await startLesson(tester, 'La Cucaracha');
      await tester.tap(noteFor(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(read<LessonProvider>(tester).step, 1);
    });

    testWidgets('el menú y el final caben en una pantalla pequeña',
        (tester) async {
      setScreenSize(tester, const Size(360, 640));
      await pumpApp(tester);
      await startLesson(tester, 'La Cucaracha');
      await playAll(tester, Melody.cucaracha);
      expect(find.text('Well done!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    /// Falla [mistakes] veces y luego completa La Cucaracha.
    Future<void> completeWith(WidgetTester tester, int mistakes) async {
      for (int i = 0; i < mistakes; i++) {
        await tester.tap(noteFor(8));
      }
      await playAll(tester, Melody.cucaracha);
    }

    testWidgets('da estrellas según los fallos y guarda el mejor resultado',
        (tester) async {
      await pumpApp(tester);
      final lesson = read<LessonProvider>(tester);
      final total = Melody.cucaracha.notes.length;
      expect(lesson.bestStars(Melody.cucaracha), isNull);
      await startLesson(tester, 'La Cucaracha');

      // Un tercio de fallos: 1 estrella.
      await completeWith(tester, total ~/ 3);
      expect(lesson.stars, 1);
      expect(find.text('${total ~/ 3} mistakes'), findsOneWidget);
      expect(lesson.bestStars(Melody.cucaracha), 1);

      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();
      expect(lesson.mistakes, 0);
      await completeWith(tester, 1);
      expect(lesson.stars, 3);
      expect(find.text('1 mistake'), findsOneWidget);

      // Un resultado peor no reemplaza al mejor.
      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();
      await completeWith(tester, 5);
      expect(lesson.stars, 2);
      expect(lesson.bestStars(Melody.cucaracha), 3);
      expect((await PrefsHelper.prefs).getInt('best_stars_cucaracha'), 3);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    });

    testWidgets('las notas rozadas al deslizar no son fallos', (tester) async {
      await pumpApp(tester);
      await startLesson(tester, 'La Cucaracha');
      final lesson = read<LessonProvider>(tester);
      await tester.tap(noteFor(1));
      final gesture = await tester.startGesture(tester.getCenter(noteFor(1)));
      await gesture.moveTo(tester.getCenter(noteFor(4)));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(lesson.step, 2);
      expect(lesson.mistakes, 0);

      await tester.tap(noteFor(4));
      await tester.pumpAndSettle();
      expect(lesson.mistakes, 1);
    });

    testWidgets('el menú muestra el mejor resultado guardado', (tester) async {
      await pumpApp(tester, prefs: {'best_stars_cucaracha': 2});
      await tester.tap(find.byIcon(Icons.queue_music));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.lightbulb_outline));
      await tester.pumpAndSettle();
      final rating = find.descendant(
        of: find.widgetWithText(ListTile, 'La Cucaracha'),
        matching: find.byType(StarRating),
      );
      expect(tester.widget<StarRating>(rating).stars, 2);
      expect(
        find.descendant(of: rating, matching: find.byIcon(Icons.star)),
        findsNWidgets(2),
      );
    });
  });

  for (final (language, about, name) in [
    ('en', 'About', 'XyloTapp'),
    ('es', 'Acerca de', 'XiloTapp'),
  ]) {
    testWidgets('muestra el nombre $name con la app en "$language"',
        (tester) async {
      await pumpApp(tester);
      await read<LocaleProvider>(tester).setLocale(Locale(language));
      await tester.pumpAndSettle();
      expect(find.text(name.toUpperCase()), findsOneWidget);
      expect(tester.widget<Title>(find.byType(Title)).title, name);
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(about), 100,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(about));
      await tester.pumpAndSettle();
      expect(find.text(name), findsOneWidget);
    });
  }

  group('número de notas', () {
    const thirteen = {'note_range': 'thirteen'};

    /// Sonidos en pantalla, de arriba abajo.
    List<int> visibleSounds(WidgetTester tester) => [
          for (final note in tester.widgetList<NoteButton>(notes)) note.sound,
        ];
    List<int> down(int from, [int to = 1]) =>
        [for (int i = from; i >= to; i--) i];

    testWidgets('+ y - cambian entre 5, 8 y 13 y se guarda', (tester) async {
      await pumpApp(tester);
      Future<void> press(Finder button, int count) async {
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(visibleSounds(tester), down(count));
      }

      bool isEnabled(Finder icon) => tester
          .widget<TextButton>(
              find.ancestor(of: icon, matching: find.byType(TextButton)))
          .enabled;

      expect(visibleSounds(tester), down(8));
      await press(add, 13);
      expect(isEnabled(add), isFalse);
      expect((await PrefsHelper.prefs).getString('note_range'), 'thirteen');
      await press(add, 13);
      await press(remove, 8);
      expect(isEnabled(add) && isEnabled(remove), isTrue);
      await press(remove, 5);
      expect(isEnabled(remove), isFalse);
      await press(add, 8);
    });

    testWidgets('la transición es continua y conserva las barras',
        (tester) async {
      await pumpApp(tester);
      final lowest = find.byWidgetPredicate(
        (w) => w is NoteButton && w.sound == 1,
      );
      final state = tester.state(lowest);
      for (final button in [add, remove, remove, add]) {
        final initial = tester.getSize(lowest).height;
        var height = initial;
        await tester.tap(button);
        for (int i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          final next = tester.getSize(lowest).height;
          expect((next - height).abs(), lessThan(8));
          height = next;
        }
        expect(height, isNot(initial));
        expect(tester.hasRunningAnimations, isFalse);
      }
      expect(tester.state(lowest), same(state));
    });

    testWidgets('quien tenía 14 notas pasa a 13', (tester) async {
      await pumpApp(tester, prefs: {'note_range': 'fourteen'});
      expect(visibleSounds(tester), down(13));
    });

    testWidgets('mantiene el orden al cambiar deprisa', (tester) async {
      await pumpApp(tester, prefs: thirteen);
      for (final button in [remove, remove, add, add, remove, add]) {
        await tester.tap(button);
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
      expect(visibleSounds(tester), down(13));
    });

    testWidgets('escuchar una melodía también amplía el xilófono',
        (tester) async {
      await pumpApp(tester, prefs: {'note_range': 'five'});
      final melodies = read<MelodyProvider>(tester)..play(Melody.cucaracha);
      await tester.pump(const Duration(milliseconds: 500));
      expect(visibleSounds(tester), down(8));
      melodies.stop();
      await tester.pumpAndSettle();
      expect(visibleSounds(tester), down(5));
    });

    testWidgets('conserva los colores guardados por posición', (tester) async {
      final color = Colors.black.toARGB32();
      await pumpApp(tester, prefs: {...thirteen, 'note_color_7': color});
      Color colorOf(int sound) => tester
          .widgetList<NoteButton>(notes)
          .firstWhere((n) => n.sound == sound)
          .color;
      expect(colorOf(1).toARGB32(), color);
      expect(colorOf(7), noteList.firstWhere((n) => n.sound == 7).color);
      final prefs = await PrefsHelper.prefs;
      expect(prefs.getInt('note_color_sound_1'), color);
      expect(prefs.getInt('note_color_7'), isNull);
    });

    for (final (range, size) in [
      for (final range in [NoteRange.five, NoteRange.thirteen])
        for (final size in const [Size(360, 640), Size(640, 360)]) (range, size),
    ]) {
      testWidgets('las ${range.count} notas caben y se tocan en $size', (tester) async {
        setScreenSize(tester, size);
        await pumpApp(tester, prefs: {'note_range': range.name});
        expect(tester.takeException(), isNull);
        final played = <int>[];
        final subscription =
            read<NotePlayer>(tester).played.listen((e) => played.add(e.sound));
        addTearDown(subscription.cancel);
        for (final sound in down(range.count)) {
          final bar = find.byWidgetPredicate(
              (w) => w is NoteButton && w.sound == sound);
          final rect = tester.getRect(
              find.descendant(of: bar, matching: find.byType(VibratingBar)));
          for (final icon in [Icons.settings, Icons.queue_music]) {
            final button = tester.getRect(find.ancestor(
                of: find.byIcon(icon), matching: find.byType(IconButton)));
            expect(button.overlaps(rect), isFalse);
          }
          await tester.tapAt(rect.center);
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(played, down(range.count));
        await tester.pumpAndSettle();
      });
    }
  });

  group('notas que caen', () {
    Finder noteFor(int sound) => find.byWidgetPredicate(
          (widget) => widget is NoteButton && widget.sound == sound,
        );

    /// Avanza la partida en pasos cortos hasta [target].
    Future<void> advanceTo(WidgetTester tester, Duration target) async {
      final game = read<FallingNotesProvider>(tester);
      while (!game.isCompleted && game.elapsed.value < target) {
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    Future<FallingNotesProvider> startGame(WidgetTester tester) async {
      await chooseMelody(tester, Icons.south, 'La Cucaracha');
      return read<FallingNotesProvider>(tester);
    }

    /// Toca cada nota a su tiempo, más [offset], salvo las primeras [skip].
    Future<void> playAll(
      WidgetTester tester, {
      int skip = 0,
      Duration offset = Duration.zero,
    }) async {
      final game = read<FallingNotesProvider>(tester);
      final schedule = [
        for (final range in NoteRange.thirteen.notes) ...game.notesFor(range.sound),
      ]..sort((a, b) => a.due.compareTo(b.due));
      for (final note in schedule.skip(skip)) {
        await advanceTo(tester, note.due + offset);
        await tester.tap(noteFor(note.sound));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('tocar a tiempo da 3 estrellas y se guardan', (tester) async {
      await pumpApp(tester);
      final game = await startGame(tester);
      await playAll(tester);
      expect(game.mistakes, 0);
      expect(game.stars, 3);
      expect(find.text('Well done!'), findsOneWidget);
      final prefs = await PrefsHelper.prefs;
      expect(prefs.getInt('best_stars_falling_cucaracha'), 3);
      // No se mezcla con el resultado de "Seguir la luz".
      expect(prefs.getInt('best_stars_cucaracha'), isNull);

      await tester.tap(find.text('Play again'));
      await tester.pump();
      expect(game.isActive, isTrue);
      expect(game.isCompleted, isFalse);
      game.stop();
      await tester.pumpAndSettle();
    });

    testWidgets('acepta toques algo adelantados o retrasados', (tester) async {
      await pumpApp(tester);
      for (final offset in const [-120, 120]) {
        final game = await startGame(tester);
        await playAll(tester, offset: Duration(milliseconds: offset));
        expect(game.mistakes, 0, reason: '$offset ms');
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('cuenta las notas perdidas y los toques de más',
        (tester) async {
      await pumpApp(tester);
      final game = await startGame(tester);
      await playAll(tester, skip: 6);
      expect(game.mistakes, 6);
      expect(game.stars, 2);
      await tester.tap(find.text('Play again'));
      await tester.pump();

      // Aporrear una nota no sirve para ganar.
      for (int i = 0; i < Melody.cucaracha.notes.length; i++) {
        await tester.tap(noteFor(7));
      }
      await playAll(tester);
      expect(game.mistakes, Melody.cucaracha.notes.length);
      expect(game.stars, 0);
    });

    testWidgets('avisa en la barra de cada acierto y cada fallo',
        (tester) async {
      await pumpApp(tester);
      final game = await startGame(tester);
      final first = game.notesFor(1).first;

      // Demasiado pronto: fallo, y el aviso desaparece solo.
      await tester.tap(noteFor(1));
      expect(game.feedbackFor(1)?.isHit, isFalse);
      expect(game.feedbackFor(4), isNull);
      await advanceTo(tester,
          game.elapsed.value + FallingNotesProvider.feedbackDuration);
      expect(game.feedbackFor(1), isNull);

      await advanceTo(tester, first.due);
      await tester.tap(noteFor(1));
      expect(game.feedbackFor(1)?.isHit, isTrue);

      // Dejar pasar una nota también es un fallo.
      final missed = game.notesFor(4).first;
      await advanceTo(tester,
          missed.due + FallingNotesProvider.tolerance + const Duration(milliseconds: 20));
      expect(game.feedbackFor(4)?.isHit, isFalse);
      game.stop();
      await tester.pumpAndSettle();
    });

    testWidgets('sin tocar nada no da estrellas ni felicita', (tester) async {
      await pumpApp(tester);
      final game = await startGame(tester);
      await tester.pumpAndSettle();
      expect(game.isCompleted, isTrue);
      expect(find.text('Try again!'), findsOneWidget);
      expect(game.bestStars(Melody.cucaracha), isNull);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(game.isActive, isFalse);
      expect(find.byIcon(Icons.queue_music), findsOneWidget);
    });

    testWidgets('se detiene al salir y devuelve las notas que había',
        (tester) async {
      await pumpApp(tester);
      await tester.tap(remove);
      await tester.pumpAndSettle();

      final game = await startGame(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(notes, findsNWidgets(8));
      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      expect(game.isActive, isFalse);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(notes, findsNWidgets(5));

      await startGame(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(game.isActive, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    });

    testWidgets('funciona con 13 notas en horizontal', (tester) async {
      setScreenSize(tester, const Size(640, 360));
      await pumpApp(tester, prefs: {'note_range': 'thirteen'});
      final game = await startGame(tester);
      await playAll(tester);
      expect(game.stars, 3);
      expect(tester.takeException(), isNull);
    });
  });

  group('compartir el resultado', () {
    /// Termina María tenía un corderito en "Seguir la luz".
    Future<void> completeLesson(WidgetTester tester) async {
      read<LessonProvider>(tester).start(Melody.mary);
      await tester.pumpAndSettle();
      final player = read<NotePlayer>(tester);
      for (final note in Melody.mary.notes) {
        player.play(note.sound);
      }
      await tester.pumpAndSettle();
    }

    void replaceShare(Future<void> Function(ShareParams) share) {
      final original = Sharing.share;
      addTearDown(() => Sharing.share = original);
      Sharing.share = share;
    }

    /// Pulsa Compartir y espera a que se cree la imagen, que usa tiempo real.
    Future<void> tapShare(WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.tap(find.text('Share'));
        await tester.pump();
        final button = find.widgetWithText(FilledButton, 'Share');
        for (int i = 0; i < 100; i++) {
          if (tester.widget<FilledButton>(button).enabled) break;
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
    }

    testWidgets('comparte una imagen con el texto del resultado',
        (tester) async {
      final shared = <ShareParams>[];
      replaceShare((params) async => shared.add(params));
      await pumpApp(tester);
      await completeLesson(tester);
      await tapShare(tester);

      final params = shared.single;
      expect(params.text,
          'I got 3 stars on Mary Had a Little Lamb with XyloTapp!');
      expect(params.fileNameOverrides, ['xylotapp_mary.png']);
      final size = await tester.runAsync(() async {
        final image = await decodeImageFromList(
          await params.files!.single.readAsBytes(),
        );
        return Size(image.width.toDouble(), image.height.toDouble());
      });
      expect(size, const Size(1080, 1350));
      expect(find.text('The image could not be shared.'), findsNothing);
    });

    testWidgets('la imagen se crea para todas las melodías y resultados',
        (tester) async {
      await tester.runAsync(() async {
        for (final melody in Melody.values) {
          for (int stars = 1; stars <= maxStars; stars++) {
            final png = await ResultImage(
              melody: melody,
              title: 'Un título tan largo que no cabe en la imagen entera',
              modeName: 'Falling notes',
              mistakes: '2 mistakes',
              challenge: 'Can you beat me?',
              appName: 'XyloTapp',
              stars: stars,
              noteColors: {for (final note in noteList) note.sound: note.color},
            ).toPng();
            expect(png, isNotEmpty);
          }
        }
      });
    });

    testWidgets('si falla lo dice y se puede reintentar', (tester) async {
      replaceShare((_) async => throw Exception('sin apps'));
      await pumpApp(tester);
      await completeLesson(tester);
      await tapShare(tester);
      expect(find.text('The image could not be shared.'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
    });

    testWidgets('sin estrellas no se ofrece compartir', (tester) async {
      await pumpApp(tester);
      read<FallingNotesProvider>(tester).start(Melody.mary);
      await tester.pumpAndSettle();
      expect(find.text('Try again!'), findsOneWidget);
      expect(find.text('Share'), findsNothing);
    });

    for (final theme in ['light', 'dark', 'ocean', 'charcoal']) {
      testWidgets('los botones se leen bien en el tema $theme', (tester) async {
        await pumpApp(tester, prefs: {'app_theme': theme});
        await completeLesson(tester);
        Color colorOf(String label) => tester
            .widget<RichText>(find.descendant(
                of: find.text(label), matching: find.byType(RichText)))
            .text
            .style!
            .color!;
        Color backgroundOf(Finder finder) => tester
            .widget<Material>(
                find.descendant(of: finder, matching: find.byType(Material)).first)
            .color!;
        double contrast(Color a, Color b) {
          final luminances = [a.computeLuminance(), b.computeLuminance()]..sort();
          return (luminances.last + 0.05) / (luminances.first + 0.05);
        }

        final dialog = backgroundOf(find.byType(AlertDialog));
        // El mínimo que recomienda WCAG para texto normal.
        for (final label in ['Close', 'Play again']) {
          expect(contrast(colorOf(label), dialog), greaterThanOrEqualTo(4.5));
        }
        expect(
          contrast(colorOf('Share'),
              backgroundOf(find.widgetWithText(FilledButton, 'Share'))),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    testWidgets('el resultado cabe en horizontal', (tester) async {
      setScreenSize(tester, const Size(640, 360));
      await pumpApp(tester);
      await completeLesson(tester);
      await tester.ensureVisible(find.text('Share'));
      await tester.pumpAndSettle();
      expect(find.text('Share').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
