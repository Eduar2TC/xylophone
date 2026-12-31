import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/ui/screens/settings_screen/settings_screen.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/circle_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melodies_hint.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melody_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_bars.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_board.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/result_dialog.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/touch_effects.dart';

class XylophoneAppScreen extends StatefulWidget {
  const XylophoneAppScreen({super.key});

  @override
  State<XylophoneAppScreen> createState() => _XylophoneAppScreenState();
} 

class _XylophoneAppScreenState extends State<XylophoneAppScreen> {
  late LessonProvider _lesson;
  late FallingNotesProvider _game;

  // Detiene la melodía si la app pasa a segundo plano
  late final AppLifecycleListener _lifecycleListener;

  // ─── Lifecycle ───────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onHide: _stopPlayback,
    );
    _lesson = context.read<LessonProvider>()..addListener(_onLessonChanged);
    _game = context.read<FallingNotesProvider>()..addListener(_onGameChanged);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _lesson.removeListener(_onLessonChanged);
    _game.removeListener(_onGameChanged);
    super.dispose();
  }

  /// Al completar una melodía, muestra el resultado y ofrece repetirla.
  Future<void> _onLessonChanged() async {
    if (!_lesson.isCompleted) return;
    final melody = _lesson.melody!;
    final repeat = await showResultDialog(
      context,
      melody: melody,
      modeName: AppLocalizations.of(context)!.follow_the_light,
      stars: _lesson.stars,
      mistakes: _lesson.mistakes,
    );
    if (!mounted) return;
    repeat ? _lesson.start(melody) : _lesson.stop();
  }

  Future<void> _onGameChanged() async {
    if (!_game.isCompleted) return;
    final melody = _game.melody!;
    final repeat = await showResultDialog(
      context,
      melody: melody,
      modeName: AppLocalizations.of(context)!.falling_notes,
      stars: _game.stars,
      mistakes: _game.mistakes,
    );
    if (!mounted) return;
    repeat ? _game.start(melody) : _game.stop();
  }

  /// Detiene lo que avanza solo; "Seguir la luz" espera al usuario.
  void _stopPlayback() {
    context.read<MelodyProvider>().stop();
    // Una partida terminada espera a que se cierre su resultado.
    if (!_game.isCompleted) _game.stop();
  }

  void _openSettings() {
    _stopPlayback();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final notesProvider = Provider.of<NotesProvider>(context);
    // Una melodía en marcha decide qué notas hacen falta.
    final canChangeRange =
        !context.select<MelodyProvider, bool>((m) => m.isPlaying) &&
            !context.select<LessonProvider, bool>((l) => l.isActive) &&
            !context.select<FallingNotesProvider, bool>((g) => g.isActive);
    return TouchEffects(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Stack(
                children: [
                  Row(
                    children: [
                      // ── Riel izquierdo ───────────────────────────────────────
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Container(
                              width: 60,
                              color: Theme.of(context).appBarTheme.backgroundColor,
                              child: RotatedBox(
                                quarterTurns: 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 15),
                                      child: CircleButton(
                                        iconData: Icons.remove,
                                        tooltip: locale.fewer_notes,
                                        onPress: canChangeRange && notesProvider.canDecrease
                                            ? notesProvider.decreaseRange
                                            : null,
                                      ),
                                    ),
                                    Text(
                                      locale.app_name.toUpperCase(),
                                      style: const TextStyle(
                                        fontFamily: 'Saira',
                                        fontSize: 25,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 15),
                                      child: CircleButton(
                                        iconData: Icons.add,
                                        tooltip: locale.more_notes,
                                        onPress: canChangeRange && notesProvider.canIncrease
                                            ? notesProvider.increaseRange
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
  
                      // ── Área de notas ────────────────────────────────────────
                      Flexible(
                        child: NoteBoard(
                          onNote: (sound, position, {required dragged}) =>
                              context.read<NotePlayer>().play(
                                    sound,
                                    position: position,
                                    dragged: dragged,
                                  ),
                          child: NoteBars(
                            range: notesProvider.range,
                            notes: notesProvider.allNotes,
                          ),
                        ),
                      ),
                    ],
                  ),
  
                  // ── Botones settings y melodías ──────────────────────────────
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          highlightColor: Colors.lightBlueAccent.withAlpha(50),
                          icon: const Icon(Icons.settings, size: 52),
                          onPressed: _openSettings,
                        ),
                        const MelodiesHint(child: MelodyButton()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
