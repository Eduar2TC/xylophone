import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';

/// Señala el botón de melodías ([child]) en la primera pausa después de tocar
/// unas notas. Deja de salir cuando se usa el botón, o tras [maxTimes] veces.
class MelodiesHint extends StatefulWidget {
  const MelodiesHint({super.key, required this.child});

  /// Cuántas veces ha salido.
  static const String timesKey = 'melodies_hint_times';
  static const int maxTimes = 3;

  /// Notas que se tocan antes de que aparezca.
  static const int notesBefore = 5;

  /// Mientras se toca se miran las barras: espera a que se haga una pausa.
  static const Duration pause = Duration(milliseconds: 1200);

  static const Duration duration = Duration(seconds: 12);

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
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 3),
      TweenSequenceItem(tween: ConstantTween(1), weight: 94),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 3),
    ]),
  );

  /// Va de 0 a 1 una vez por segundo.
  late final Animation<double> _beat = _controller.drive(
    Animatable.fromCallback((t) => t * MelodiesHint.duration.inSeconds % 1),
  );

  late final Animation<double> _pulse = _beat.drive(
    Animatable.fromCallback((t) => 1 + 0.12 * math.sin(math.pi * t)),
  );

  /// null si no hay que mostrarla más en esta sesión.
  StreamSubscription<NotePlayed>? _playedSubscription;
  Timer? _pauseTimer;
  int _notes = 0;
  int _times = 0;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _listenIfNeeded();
  }

  Future<void> _listenIfNeeded() async {
    final prefs = await PrefsHelper.prefs;
    if (!mounted) return;
    _times = prefs.getInt(MelodiesHint.timesKey) ?? 0;
    if (_times >= MelodiesHint.maxTimes) return;
    _playedSubscription = context.read<NotePlayer>().played.listen(_onPlayed);
  }

  void _onPlayed(NotePlayed event) {
    // Sin posición no la ha tocado un dedo.
    if (event.position == null) return;
    _notes++;
    _pauseTimer?.cancel();
    if (_notes >= MelodiesHint.notesBefore) {
      _pauseTimer = Timer(MelodiesHint.pause, _show);
    }
  }

  void _show() {
    _stopListening();
    _saveTimes(_times + 1);
    setState(() => _isVisible = true);
    _controller.forward(from: 0);
  }

  /// Ya se conoce el botón: no hace falta mostrarla más.
  void _onButtonPressed() {
    _stopListening();
    if (_isVisible) {
      _controller.stop();
      setState(() => _isVisible = false);
    }
    if (_times < MelodiesHint.maxTimes) _saveTimes(MelodiesHint.maxTimes);
  }

  Future<void> _saveTimes(int times) async {
    _times = times;
    await (await PrefsHelper.prefs).setInt(MelodiesHint.timesKey, times);
  }

  void _stopListening() {
    _pauseTimer?.cancel();
    _playedSubscription?.cancel();
    _playedSubscription = null;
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
          onPointerDown: (_) => _onButtonPressed(),
          child: CustomPaint(
            painter: isPulsing ? _RipplePainter(_beat) : null,
            child: ScaleTransition(
              scale: isPulsing ? _pulse : kAlwaysCompleteAnimation,
              child: widget.child,
            ),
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

/// El amarillo de las estrellas, que destaca en todos los temas.
const Color _hintColor = Color(0xffffc107);

/// Un aro que sale del botón en cada latido.
class _RipplePainter extends CustomPainter {
  _RipplePainter(this.beat) : super(repaint: beat);

  final Animation<double> beat;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOut.transform(beat.value);
    canvas.drawCircle(
      size.center(Offset.zero),
      size.shortestSide * (0.4 + 0.22 * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = _hintColor.withValues(alpha: 1 - t),
    );
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => oldDelegate.beat != beat;
}

class _Bubble extends StatelessWidget {
  const _Bubble();

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Container(
      // Cabe en el hueco que dejan las barras más cortas.
      constraints: BoxConstraints(
        maxWidth: (screen.width * 0.26).clamp(92.0, 118.0),
      ),
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 5),
      decoration: const ShapeDecoration(
        color: _hintColor,
        shape: _BubbleBorder(),
      ),
      child: Semantics(
        liveRegion: true,
        child: Text(
          AppLocalizations.of(context)!.melodies_hint,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Saira',
            fontWeight: FontWeight.bold,
            // En horizontal hay menos alto antes de la siguiente barra.
            fontSize: screen.height < 400 ? 13 : 15,
            height: 1.15,
            color: const Color(0xff1e1c14),
          ),
        ),
      ),
    );
  }
}

/// Bocadillo con una flecha hacia el centro del botón, que está encima.
class _BubbleBorder extends ShapeBorder {
  const _BubbleBorder();

  static const double _arrowHeight = 8;
  static const double _arrowRight = 34;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final body = Rect.fromLTRB(
        rect.left, rect.top + _arrowHeight, rect.right, rect.bottom);
    final tip = Offset(rect.right - _arrowRight, rect.top);
    return Path()
      ..addRRect(RRect.fromRectAndRadius(body, const Radius.circular(12)))
      ..addPolygon([
        tip,
        Offset(tip.dx + 9, body.top + 1),
        Offset(tip.dx - 9, body.top + 1),
      ], true);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
