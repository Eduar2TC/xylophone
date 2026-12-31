import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/providers/animation_settings_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/note_naming_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/bars_entrance.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/falling_notes_lane.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/lesson_highlight.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/note_board.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/bar_vibration.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/touch_effects.dart';

class NoteButton extends StatefulWidget {
  final Color color;
  final int sound;
  final String name;
  final BarsEntrance entrance;

  const NoteButton({
    super.key,
    required this.color,
    required this.sound,
    required this.name,
    required this.entrance,
  });

  @override
  State<NoteButton> createState() => _NoteButtonState();
}

class _NoteButtonState extends State<NoteButton>
    with SingleTickerProviderStateMixin {
  static const double _lowBarHeight = 32;
  static const double _horizontalPadding = 12;
  static const double _circleSize = 25;

  /// Distancia del centro del círculo al final de la barra.
  static const double _circleInset = _horizontalPadding + _circleSize / 2;

  late final BarVibration _vibration;
  late final NotePlayer _notePlayer;
  late final StreamSubscription<NotePlayed> _playedSubscription;

  @override
  void initState() {
    super.initState();
    _vibration = BarVibration(sound: widget.sound, vsync: this);
    _notePlayer = context.read<NotePlayer>();
    _playedSubscription = _notePlayer.played
        .where((event) => event.sound == widget.sound)
        .listen(_onPlayed);
    if (!widget.entrance.isCompleted) {
      widget.entrance.addListener(_onEntrance);
    }
  }

  /// Vibra al llegar a su sitio, como si la hubieran golpeado.
  void _onEntrance() {
    if (!widget.entrance.hasArrived(widget.sound)) return;
    widget.entrance.removeListener(_onEntrance);
    final settings = context.read<AnimationSettingsProvider>();
    if (settings.vibrationAnimationEnabled) _vibration.strike();
  }

  @override
  void dispose() {
    widget.entrance.removeListener(_onEntrance);
    _playedSubscription.cancel();
    _vibration.dispose();
    super.dispose();
  }

  /// Muestra las animaciones activadas cuando suena esta nota.
  void _onPlayed(NotePlayed event) {
    final settings = context.read<AnimationSettingsProvider>();
    final position = event.position ?? _globalCenter();

    if (settings.vibrationAnimationEnabled) _vibration.strike();
    final effects = TouchEffects.of(context);
    if (settings.musicNotesEnabled) {
      effects.showMusicNote(position, widget.color);
    }
    if (settings.particlesEnabled) effects.showSparks(position, widget.color);
  }

  Offset _globalCenter() {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  /// Con [isLow] el nombre va sin girar: en una barra muy baja no se leería.
  Widget _buildBar(String label, {required bool isLow}) {
    final theme = Theme.of(context);
    return FallingNotesLane(
      sound: widget.sound,
      targetInset: _circleInset,
      vibration: _vibration,
      child: VibratingBar(
        vibration: _vibration,
        color: widget.color,
        contentInset: _circleInset,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _horizontalPadding,
            vertical: isLow ? 2 : 8,
          ),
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
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 30,
                        color: theme.textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.secondary,
                ),
                width: _circleSize,
                height: _circleSize,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label =
        context.watch<NoteNamingProvider>().naming.labelFor(widget.name);

    final isLessonTarget = context
        .select<LessonProvider, bool>((l) => l.targetSound == widget.sound);

    final bar = _buildBar(label, isLow: false);
    final lowBar = _buildBar(label, isLow: true);

    final content = NoteTarget(
      sound: widget.sound,
      // Permite tocar la nota con un lector de pantalla.
      child: Semantics(
        button: true,
        label: label,
        selected: isLessonTarget,
        excludeSemantics: true,
        onTap: () => _notePlayer.play(widget.sound),
        // Ya construidas, para que cambiar de altura no las reconstruya.
        child: GrowingBar(
          entrance: widget.entrance,
          sound: widget.sound,
          child: LayoutBuilder(
            builder: (_, constraints) =>
                constraints.maxHeight < _lowBarHeight ? lowBar : bar,
          ),
        ),
      ),
    );

    return LessonHighlight(sound: widget.sound, child: content);
  }
}
