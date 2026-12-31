import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/star_rating.dart';

String melodyName(AppLocalizations locale, Melody melody) => switch (melody) {
      Melody.mary => locale.melody_mary,
      Melody.twinkle => locale.melody_twinkle,
      Melody.frereJacques => locale.melody_frere_jacques,
      Melody.odeToJoy => locale.melody_ode_to_joy,
      Melody.jingleBells => locale.melody_jingle_bells,
      Melody.cucaracha => locale.melody_cucaracha,
    };

/// Qué se puede hacer con una melodía.
enum _MelodyMode {
  listen(Icons.play_arrow),
  followTheLight(Icons.lightbulb_outline),
  fallingNotes(Icons.south);

  const _MelodyMode(this.icon);

  final IconData icon;

  String name(AppLocalizations locale) => switch (this) {
        listen => locale.listen,
        followTheLight => locale.follow_the_light,
        fallingNotes => locale.falling_notes,
      };
}

/// Abre el menú para elegir un modo y una melodía, o detiene la actual.
class MelodyButton extends StatelessWidget {
  const MelodyButton({super.key});

  static const double _iconSize = 52;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final melodies = context.watch<MelodyProvider>();
    final lesson = context.watch<LessonProvider>();
    final game = context.watch<FallingNotesProvider>();

    if (melodies.isPlaying || lesson.isActive || game.isActive) {
      return IconButton(
        tooltip: melodies.isPlaying ? locale.stop_melody : locale.stop_lesson,
        icon: const Icon(Icons.stop_circle_outlined, size: _iconSize),
        // Solo uno está activo; detener los demás no hace nada.
        onPressed: () {
          melodies.stop();
          lesson.stop();
          game.stop();
        },
      );
    }

    Future<void> chooseMelody(_MelodyMode mode) async {
      final melody = await showDialog<Melody>(
        context: context,
        builder: (_) => _MelodyDialog(
          title: mode.name(locale),
          starsFor: switch (mode) {
            _MelodyMode.listen => null,
            _MelodyMode.followTheLight => lesson.bestStars,
            _MelodyMode.fallingNotes => game.bestStars,
          },
        ),
      );
      if (melody == null) return;
      switch (mode) {
        case _MelodyMode.listen:
          melodies.play(melody);
        case _MelodyMode.followTheLight:
          lesson.start(melody);
        case _MelodyMode.fallingNotes:
          game.start(melody);
      }
    }

    return PopupMenuButton<_MelodyMode>(
      tooltip: locale.play_melody,
      color: theme.dialogTheme.backgroundColor,
      icon: const Icon(Icons.queue_music, size: _iconSize),
      onSelected: chooseMelody,
      itemBuilder: (_) => [
        for (final mode in _MelodyMode.values)
          PopupMenuItem(
            value: mode,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(mode.icon, color: theme.iconTheme.color),
              title: Text(mode.name(locale), style: theme.textTheme.bodyLarge),
            ),
          ),
      ],
    );
  }
}

/// Lista de melodías de un modo, con el mejor resultado de cada una.
class _MelodyDialog extends StatelessWidget {
  const _MelodyDialog({required this.title, required this.starsFor});

  final String title;

  /// null si el modo no da estrellas.
  final int? Function(Melody melody)? starsFor;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    return SimpleDialog(
      title: Text(title),
      children: [
        for (final melody in Melody.values)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            title: Text(melodyName(locale, melody), style: textStyle),
            subtitle: starsFor == null
                ? null
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StarRating(stars: starsFor!(melody) ?? 0, size: 18),
                  ),
            onTap: () => Navigator.of(context).pop(melody),
          ),
      ],
    );
  }
}
