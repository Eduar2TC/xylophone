import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/core/models/note_data.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';
import 'package:xylophone/providers/notes_provider.dart';
import 'package:xylophone/ui/screens/settings_screen/settings_screen.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/animated_note_item.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/circle_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melody_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_board.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_button_wrapper.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_entry.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/star_rating.dart';

class XylophoneAppScreen extends StatefulWidget {
  const XylophoneAppScreen({super.key});

  @override
  State<XylophoneAppScreen> createState() => _XylophoneAppScreenState();
} 

class _XylophoneAppScreenState extends State<XylophoneAppScreen> with TickerProviderStateMixin {
  // Una sola lista reemplaza: _visibleNotes, _initialIds, _enterControllers, _exitControllers
  final List<NoteEntry> _entries = [];

  // Controller único para el stagger inicial
  late final AnimationController _masterCtrl;

  late NotesProvider _notesProvider;
  late LessonProvider _lesson;

  // Detiene la melodía si la app pasa a segundo plano
  late final AppLifecycleListener _lifecycleListener;
  bool _initialized = false;

  /// Returns a map of sound -> NoteData for O(1) color lookups
  Map<int, NoteData> get _notesBySound => {
    for (final note in _notesProvider.notes) note.sound: note
  };

  // ─── Lifecycle ───────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onHide: () => context.read<MelodyProvider>().stop(),
    );
    _masterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _setupInitialEntries();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _notesProvider.removeListener(_onNotesChanged);
    _lesson.removeListener(_onLessonChanged);
    _masterCtrl.dispose();
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  // ─── Setup inicial ───────────────────────────────────────────────────────────

  void _setupInitialEntries() {
    _notesProvider = Provider.of<NotesProvider>(context, listen: false);
    final notes = List<NoteData>.from(_notesProvider.notes);

    for (var i = 0; i < notes.length; i++) {
      _entries.add(NoteEntry(
        note: notes[i],
        enterCtrl: _masterCtrl,
        isInitial: true,
        staggerIndex: i,
        staggerTotal: notes.length,
      ));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _masterCtrl.forward();
    });

    _notesProvider.addListener(_onNotesChanged);
    _lesson = context.read<LessonProvider>()..addListener(_onLessonChanged);
  }

  // ─── Sincronización con el provider ─────────────────────────────────────────

  void _onNotesChanged() {
    final newNotes = List<NoteData>.from(_notesProvider.notes);

    // Entradas: notas que el provider tiene pero no están en _entries
    for (final note in newNotes) {
      final alreadyVisible = _entries.any((e) => e.note.sound == note.sound);
      if (!alreadyVisible) {
        final ctrl = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 350),
        );
        final entry = NoteEntry(note: note, enterCtrl: ctrl);
        // Por sonido y no por posición: puede haber notas saliendo entre medias.
        final next = _entries.indexWhere((e) => e.note.sound < note.sound);
        final insertIndex = next == -1 ? _entries.length : next;

        setState(() => _entries.insert(insertIndex, entry));

        Future<void>.delayed(const Duration(milliseconds: 20), () {
          if (mounted) ctrl.forward();
        });
      }
    }

    // Salidas: entries que ya no están en el provider, o que han vuelto a él
    // antes de que terminara su animación de salida.
    for (final entry in List<NoteEntry>.from(_entries)) {
      final stillExists = newNotes.any((n) => n.sound == entry.note.sound);
      if (!stillExists && !entry.isExiting) {
        _startExit(entry);
      } else if (stillExists && entry.isExiting) {
        _cancelExit(entry);
      }
    }
  }

  void _startExit(NoteEntry entry) {
    final exitCtrl = entry.exitCtrl ??
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        );
    setState(() {
      entry.exitCtrl = exitCtrl;
      entry.isExiting = true;
    });

    // Si la salida se cancela con reverse(), este callback no se ejecuta.
    exitCtrl.forward().whenComplete(() {
      if (!mounted) return;
      setState(() => _entries.remove(entry));
      entry.dispose();
    });
  }

  void _cancelExit(NoteEntry entry) {
    setState(() => entry.isExiting = false);
    entry.exitCtrl!.reverse();
  }

  /// Al completar una melodía, felicita y ofrece repetirla.
  Future<void> _onLessonChanged() async {
    if (!_lesson.isCompleted) return;
    final melody = _lesson.melody!;
    final stars = _lesson.stars;
    final mistakes = _lesson.mistakes;
    final repeat = await showDialog<bool>(
      context: context,
      // Evita cerrarlo sin querer si se sigue tocando.
      barrierDismissible: false,
      builder: (context) {
        final locale = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(locale.lesson_done_title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StarRating(stars: stars, size: 48),
              const SizedBox(height: 12),
              Text(
                locale.lesson_done_message(melodyName(locale, melody)),
                textAlign: TextAlign.center,
              ),
              Text(locale.lesson_mistakes(mistakes)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(locale.close),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(locale.repeat),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    repeat ?? false ? _lesson.start(melody) : _lesson.stop();
  }

  void _openSettings() {
    context.read<MelodyProvider>().stop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final notesProvider = Provider.of<NotesProvider>(context);
    // Durante la práctica hacen falta todas las notas.
    final canEditNotes =
        !context.select<LessonProvider, bool>((l) => l.isActive);
    final width = MediaQuery.of(context).size.width;
    const double basePadding = 55.0;
    // Con 14 notas las barras son más bajas y necesitan el espacio.
    final double noteGap = notesProvider.range == NoteRange.eight ? 10 : 5;

    final notesList = List<Widget>.generate(_entries.length, (i) {
      final entry = _entries[i];
      final visibleCount = _entries.isNotEmpty ? _entries.length : 1;
      final rawPadding = width * (basePadding - (basePadding / visibleCount * i) - basePadding / visibleCount) / 100;
      final paddingRight = math.max(0.0, rawPadding);

      return Expanded(
        flex: 1,
        child: AnimatedNoteItem(
          key: ValueKey(entry.note.sound),
          enter: entry.enterAnimation(_masterCtrl),
          exit: entry.exitAnim,
          isInitial: entry.isInitial,
          // Una nota que está saliendo ya no se puede tocar.
          child: IgnorePointer(
            ignoring: entry.isExiting,
            child: NoteButtonWrapper(
              name: entry.note.name,
              sound: entry.note.sound,
              color: (_notesBySound[entry.note.sound] ?? entry.note).color,
              padding: EdgeInsets.fromLTRB(0, 0, paddingRight, noteGap),
            ),
          ),
        ),
      );
    });

    return Scaffold(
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
                                      onPress: canEditNotes ? notesProvider.removeNote : null,
                                    ),
                                  ),
                                  Text(
                                    AppLocalizations.of(context)!.app_name.toUpperCase(),
                                    style: const TextStyle(
                                      fontFamily: 'MetronicProBold',
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 15),
                                    child: CircleButton(
                                      iconData: Icons.add,
                                      onPress: canEditNotes ? notesProvider.addNote : null,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _entries.isNotEmpty
                              ? notesList
                              : [
                                  Expanded(
                                    child: Center(
                                      child: TweenAnimationBuilder<double>(
                                        duration: const Duration(milliseconds: 500),
                                        curve: Curves.decelerate,
                                        tween: Tween<double>(begin: 0.0, end: 1.0),
                                        builder: (context, value, _) => Transform.translate(
                                          offset: Offset(-width / 2 + value * width / 2, 0),
                                          child: AnimatedOpacity(
                                            duration: const Duration(milliseconds: 500),
                                            opacity: value,
                                            child: Text(
                                              AppLocalizations.of(context)!.no_notes_available,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 30,
                                                fontFamily: 'MetronicProBold',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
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
                    children: [
                      IconButton(
                        highlightColor: Colors.lightBlueAccent.withAlpha(50),
                        icon: const Icon(Icons.settings, size: 52),
                        onPressed: _openSettings,
                      ),
                      const MelodyButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
