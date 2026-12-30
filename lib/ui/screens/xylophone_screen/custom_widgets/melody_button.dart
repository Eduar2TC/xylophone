import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/lesson_provider.dart';
import 'package:xylophone/providers/melody_provider.dart';

String melodyName(AppLocalizations locale, Melody melody) => switch (melody) {
      Melody.twinkle => locale.melody_twinkle,
      Melody.cucaracha => locale.melody_cucaracha,
    };

/// Abre el menú para escuchar o practicar una melodía, o detiene la actual.
class MelodyButton extends StatelessWidget {
  const MelodyButton({super.key});

  static const double _iconSize = 52;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final melodies = context.watch<MelodyProvider>();
    final lesson = context.watch<LessonProvider>();

    if (melodies.isPlaying || lesson.isActive) {
      return IconButton(
        tooltip: lesson.isActive ? locale.stop_lesson : locale.stop_melody,
        icon: const Icon(Icons.stop_circle_outlined, size: _iconSize),
        onPressed: lesson.isActive ? lesson.stop : melodies.stop,
      );
    }

    PopupMenuItem<VoidCallback> item(
      Melody melody, {
      required IconData icon,
      required String mode,
      required VoidCallback onSelected,
    }) =>
        PopupMenuItem(
          value: onSelected,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: theme.iconTheme.color),
            title: Text(
              melodyName(locale, melody),
              style: theme.textTheme.bodyLarge,
            ),
            subtitle: Text(mode, style: theme.textTheme.bodyMedium),
          ),
        );

    return PopupMenuButton<VoidCallback>(
      tooltip: locale.play_melody,
      color: theme.dialogTheme.backgroundColor,
      icon: const Icon(Icons.queue_music, size: _iconSize),
      onSelected: (start) => start(),
      itemBuilder: (_) => [
        for (final melody in Melody.values)
          item(
            melody,
            icon: Icons.play_arrow,
            mode: locale.listen,
            onSelected: () => melodies.play(melody),
          ),
        const PopupMenuDivider(),
        for (final melody in Melody.values)
          item(
            melody,
            icon: Icons.lightbulb_outline,
            mode: locale.follow_the_light,
            onSelected: () => lesson.start(melody),
          ),
      ],
    );
  }
}
