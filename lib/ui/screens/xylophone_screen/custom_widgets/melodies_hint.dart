import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';

/// Señala una sola vez el botón de melodías ([child]), cuando ya se han tocado
/// unas cuantas notas. Quien lo descubre antes por su cuenta no ve la pista.
class MelodiesHint extends StatefulWidget {
  const MelodiesHint({super.key, required this.child});

  static const String seenKey = 'melodies_hint_seen';

  /// Notas que se tocan antes de que aparezca.
  static const int notesBefore = 10;

  static const Duration duration = Duration(seconds: 8);

  final Widget child;

  @override
  State<MelodiesHint> createState() => _MelodiesHintState();
}

class _MelodiesHintState extends State<MelodiesHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: MelodiesHint.duration,
    // Sin animaciones en el sistema debe durar lo mismo, para poder leerla.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
      if (status.isCompleted) setState(() => _isVisible = false);
    });

  late final Animation<double> _opacity = _controller.drive(
    TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 4),
      TweenSequenceItem(tween: ConstantTween(1), weight: 92),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 4),
    ]),
  );

  /// Un latido por segundo.
  late final Animation<double> _pulse = _controller.drive(
    Animatable.fromCallback(
      (t) =>
          1 +
          0.06 *
              (1 -
                  math.cos(
                      2 * math.pi * MelodiesHint.duration.inSeconds * t)),
    ),
  );

  late final Listenable _modes;

  StreamSubscription<NotePlayed>? _playedSubscription;
  int _notes = 0;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _modes = Listenable.merge([
      context.read<MelodyProvider>(),
      context.read<LessonProvider>(),
      context.read<FallingNotesProvider>(),
    ]);
    _listenUnlessSeen();
  }

  Future<void> _listenUnlessSeen() async {
    final prefs = await PrefsHelper.prefs;
    if (!mounted || (prefs.getBool(MelodiesHint.seenKey) ?? false)) return;
    _playedSubscription = context.read<NotePlayer>().played.listen(_onPlayed);
    _modes.addListener(_onModeChanged);
  }

  void _onPlayed(NotePlayed event) {
    // Sin posición no la ha tocado un dedo.
    if (event.position == null || ++_notes < MelodiesHint.notesBefore) return;
    _finish();
    setState(() => _isVisible = true);
    _controller.forward(from: 0);
  }

  void _onModeChanged() {
    final isActive = context.read<MelodyProvider>().isPlaying ||
        context.read<LessonProvider>().isActive ||
        context.read<FallingNotesProvider>().isActive;
    if (isActive) _dismiss();
  }

  void _dismiss() {
    if (_isVisible) {
      _controller.stop();
      setState(() => _isVisible = false);
    }
    _finish();
  }

  /// No volverá a salir, tampoco al reabrir la app.
  Future<void> _finish() async {
    if (_playedSubscription == null) return;
    _stopListening();
    await (await PrefsHelper.prefs).setBool(MelodiesHint.seenKey, true);
  }

  void _stopListening() {
    _playedSubscription?.cancel();
    _playedSubscription = null;
    _modes.removeListener(_onModeChanged);
  }

  @override
  void dispose() {
    _stopListening();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPulsing = _isVisible && !MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Listener(
          onPointerDown: (_) => _dismiss(),
          child: ScaleTransition(
            scale: isPulsing ? _pulse : kAlwaysCompleteAnimation,
            child: widget.child,
          ),
        ),
        if (_isVisible)
          // Los toques llegan a las notas que pueda haber debajo.
          IgnorePointer(
            child: FadeTransition(opacity: _opacity, child: const _Bubble()),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      // Cabe en el hueco que dejan las barras más cortas.
      constraints: BoxConstraints(
        maxWidth:
            (MediaQuery.sizeOf(context).width * 0.26).clamp(92.0, 118.0),
      ),
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.iconTheme.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Semantics(
        liveRegion: true,
        child: Text(
          AppLocalizations.of(context)!.melodies_hint,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Saira',
            fontWeight: FontWeight.bold,
            fontSize: 14,
            height: 1.2,
            color: theme.colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}
