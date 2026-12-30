import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_shake_animated/flutter_shake_animated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xylophone/app/app.dart';
import 'package:xylophone/core/constants/app_themes.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/helpers/system_haptics.dart';
import 'package:xylophone/providers/animation_settings_provider.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';
import 'package:xylophone/providers/locale_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/providers/theme_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/animated_note_label.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/sparks.dart';

Future<void> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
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
        ChangeNotifierProvider(create: (context) => MelodyProvider(context.read<NotePlayer>())),
        ChangeNotifierProvider(create: (_) => NoteNamingProvider()),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

T read<T>(WidgetTester tester) =>
    tester.element(find.byType(App)).read<T>();

void main() {
  final notes = find.byType(NoteButton);
  final add = find.byIcon(Icons.add);
  final remove = find.byIcon(Icons.remove);

  testWidgets('quita todas las notas y vuelve a añadir una', (tester) async {
    await pumpApp(tester);
    expect(notes, findsNWidgets(8));

    for (int i = 0; i < 8; i++) {
      await tester.tap(remove);
      await tester.pumpAndSettle();
    }
    expect(notes, findsNothing);
    expect(find.text('No notes available'), findsOneWidget);

    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(notes, findsOneWidget);
  });

  testWidgets('una nota añadida durante su salida sigue visible',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(remove);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(notes, findsNWidgets(8));

    // Quitar, añadir y quitar otra vez termina sin la nota.
    await tester.tap(remove);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(add);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(notes, findsNWidgets(7));
  });

  testWidgets('la etiqueta flotante no captura los toques', (tester) async {
    await pumpApp(tester);
    final labels = find.byType(AnimatedNoteLabel);
    await tester.tapAt(tester.getCenter(notes.at(3)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(
      tester.getCenter(find.descendant(of: labels, matching: find.byType(Text))),
    );
    await tester.pump();
    expect(labels, findsNWidgets(2));
    await tester.pumpAndSettle();
  });

  testWidgets('restablecer colores no devuelve las notas quitadas',
      (tester) async {
    await pumpApp(tester);
    final provider = read<NotesProvider>(tester);
    final original = provider.notes.first.color;
    await provider.updateNoteColor(0, Colors.black);
    await tester.tap(remove);
    await tester.pumpAndSettle();

    await provider.resetColors();
    await tester.pumpAndSettle();
    expect(provider.notes.first.color, original);
    expect(notes, findsNWidgets(7));
    expect((await PrefsHelper.prefs).getInt('note_color_0'), isNull);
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

  testWidgets('los ajustes de sonido y vibración funcionan y se guardan',
      (tester) async {
    final haptics = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await pumpApp(tester);
    await tester.tap(notes.first);
    await tester.pumpAndSettle();
    expect(haptics, hasLength(1));

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    for (final label in ['Sound on touch', 'Vibrate on touch']) {
      final toggle = find.descendant(
        of: find.widgetWithText(ListTile, label),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggle).value, isFalse);
    }
    final prefs = await PrefsHelper.prefs;
    expect(prefs.getBool('sound_enabled'), isFalse);
    expect(prefs.getBool('haptic_enabled'), isFalse);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(notes.first);
    await tester.pumpAndSettle();
    expect(haptics, hasLength(1));
  });

  testWidgets('la interfaz se muestra en español', (tester) async {
    await pumpApp(tester);
    await read<LocaleProvider>(tester).setLocale(const Locale('es'));
    for (int i = 0; i < 8; i++) {
      await tester.tap(remove);
      await tester.pumpAndSettle();
    }
    expect(find.text('No hay notas disponibles'), findsOneWidget);
    await tester.tap(add);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<AppTheme>));
    await tester.pumpAndSettle();
    for (final name in ['Sistema', 'Claro', 'Oscuro', 'Océano', 'Carbón']) {
      expect(find.text(name), findsWidgets);
    }
    await tester.tap(find.text('Carbón').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('C'));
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
    expect(find.widgetWithText(AnimatedNoteLabel, 'Sol'), findsOneWidget);
    await tester.pumpAndSettle();

    // Un provider nuevo recupera el valor guardado.
    final reloaded = NoteNamingProvider();
    addTearDown(reloaded.dispose);
    await tester.pump();
    expect(reloaded.naming, NoteNaming.latin);
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets('los nombres latinos caben en $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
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
      final position = tester.getCenter(notes.last);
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
    expect(find.widgetWithText(AnimatedNoteLabel, 'G'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('un lector de pantalla puede tocar las notas', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    tester.semantics.tap(find.semantics.byLabel('G'));
    await tester.pump();
    expect(find.widgetWithText(AnimatedNoteLabel, 'G'), findsOneWidget);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  group('melodías', () {
    Future<void> choose(WidgetTester tester, String name) async {
      await tester.tap(find.byIcon(Icons.queue_music));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pump();
    }

    testWidgets('toca la melodía completa con su ritmo y sin vibrar',
        (tester) async {
      final haptics = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pumpApp(tester);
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
      expect(haptics, isEmpty);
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
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await pumpApp(tester);
        for (final icon in [Icons.settings, Icons.queue_music]) {
          final button = tester.getRect(
            find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton)),
          );
          for (int i = 0; i < 8; i++) {
            expect(button.overlaps(tester.getRect(find.descendant(of: notes.at(i), matching: find.byType(TextButton)))), isFalse);
          }
        }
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
      final label = tester.any(find.byType(AnimatedNoteLabel));
      final sparks = tester.any(find.byType(SparksOverlay));
      await tester.pump(const Duration(seconds: 1));
      // La letra y las chispas ya terminaron: solo sigue la sacudida.
      final shake = tester.hasRunningAnimations;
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
      expect(find.byType(ShakeWidget), findsNWidgets(8));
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

    testWidgets('avisa si el teléfono bloquea la vibración', (tester) async {
      var systemEnabled = false;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
          SystemHaptics.channel, (_) async => systemEnabled);
      addTearDown(
          () => messenger.setMockMethodCallHandler(SystemHaptics.channel, null));
      final warning =
          find.text('Touch vibration is turned off in your phone settings');

      await pumpApp(tester);
      await openSettings(tester);
      expect(warning, findsOneWidget);

      // Con el switch de la app apagado, el aviso sobra.
      await toggle(tester, 'Vibrate on touch');
      expect(warning, findsNothing);
      await toggle(tester, 'Vibrate on touch');
      expect(warning, findsOneWidget);

      // Se actualiza al volver de los ajustes del teléfono.
      systemEnabled = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(warning, findsNothing);
    });
  });

  test('los switches encendidos y apagados se distinguen en cada tema', () {
    for (final theme in [AppThemes.charcoal, AppThemes.dark, AppThemes.ocean]) {
      final track = theme.switchTheme.trackColor!;
      final thumb = theme.switchTheme.thumbColor!;
      expect(track.resolve({WidgetState.selected}), isNot(track.resolve({})));
      expect(thumb.resolve({WidgetState.selected}), Colors.white);
    }
  });
}
