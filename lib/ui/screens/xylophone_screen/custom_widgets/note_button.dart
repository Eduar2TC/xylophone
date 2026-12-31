import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_shake_animated/flutter_shake_animated.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/providers/animation_settings_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/falling_notes_lane.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/lesson_highlight.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_board.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/animated_note_label.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/sparks.dart';

class NoteButton extends StatefulWidget {
  final Color color;
  final int sound;
  final String name;

  const NoteButton({
    super.key,
    required this.color,
    required this.sound,
    required this.name,
  });

  @override
  State<NoteButton> createState() => _NoteButtonState();
}

class _NoteButtonState extends State<NoteButton> {
  static const double _lowBarHeight = 32;
  static const double _horizontalPadding = 12;
  static const double _circleSize = 25;

  AnimationController? _shakeController;

  late final NotePlayer _notePlayer;
  late final StreamSubscription<NotePlayed> _playedSubscription;

  @override
  void initState() {
    super.initState();
    _notePlayer = context.read<NotePlayer>();
    _playedSubscription = _notePlayer.played
        .where((event) => event.sound == widget.sound)
        .listen(_onPlayed);
  }

  @override
  void dispose() {
    _playedSubscription.cancel();
    _shakeController = null;
    super.dispose();
  }

  /// Muestra las animaciones activadas cuando suena esta nota.
  void _onPlayed(NotePlayed event) {
    final settings = context.read<AnimationSettingsProvider>();
    final position = event.position ?? _globalCenter();

    if (settings.vibrationAnimationEnabled) {
      _shakeController?.forward(from: 0);
    }
    if (settings.labelAnimationEnabled) _showFloatingLabel(position);
    if (settings.particlesEnabled) _showSparks(position);
  }

  Offset _globalCenter() {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _showFloatingLabel(Offset globalPosition) {
    final naming = context.read<NoteNamingProvider>().naming;
    late final OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => AnimatedNoteLabel(
        startPosition: globalPosition,
        label: naming.labelFor(widget.name),
        onComplete: () => overlayEntry.remove(),
      ),
    );
    Overlay.of(context).insert(overlayEntry);
  }

  void _showSparks(Offset globalPosition) {
    showSparksOverlay(
      context,
      globalPosition,
      color: widget.color,
      count: 12,
      duration: const Duration(milliseconds: 700),
      maxDistance: 90.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final animationSettings = Provider.of<AnimationSettingsProvider>(context);

    final label =
        context.watch<NoteNamingProvider>().naming.labelFor(widget.name);

    final isLessonTarget = context
        .select<LessonProvider, bool>((l) => l.targetSound == widget.sound);

    Widget content = NoteTarget(
      sound: widget.sound,
      // Permite tocar la nota con un lector de pantalla.
      child: Semantics(
        button: true,
        label: label,
        selected: isLessonTarget,
        excludeSemantics: true,
        onTap: () => _notePlayer.play(widget.sound),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // En barras muy bajas el nombre girado no se podría leer.
            final isLow = constraints.maxHeight < _lowBarHeight;
            return FallingNotesLane(
              sound: widget.sound,
              targetInset: _horizontalPadding + _circleSize / 2,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: _horizontalPadding,
                    vertical: isLow ? 2 : 8,
                  ),
                  elevation: 10,
                  backgroundColor: widget.color,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                onPressed: null, // Los toques los gestiona NoteBoard
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      // Reduce el nombre si la nota es muy baja o muy estrecha.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: RotatedBox(
                          quarterTurns: isLow ? 0 : 3,
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 30,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      width: _circleSize,
                      height: _circleSize,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    // Envolver en ShakeWidget solo si la vibración está habilitada
    if (animationSettings.vibrationAnimationEnabled) {
      content = ShakeWidget(
        key: ValueKey(widget.sound),
        autoPlay: false,
        enableWebMouseHover: false,
        shakeConstant: ShakeLittleConstant1(),
        duration: const Duration(seconds: 3),
        onController: (controller) {
          if (!mounted) return;
          _shakeController = controller;
        },
        child: content,
      );
    } else {
      _shakeController = null;
    }
    return LessonHighlight(sound: widget.sound, child: content);
  }
}
