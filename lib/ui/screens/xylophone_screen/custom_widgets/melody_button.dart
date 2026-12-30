import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/melody_provider.dart';

/// Abre la lista de melodías, o detiene la que está sonando.
class MelodyButton extends StatelessWidget {
  const MelodyButton({super.key});

  static const double _iconSize = 52;

  String _melodyName(AppLocalizations locale, Melody melody) => switch (melody) {
        Melody.twinkle => locale.melody_twinkle,
        Melody.cucaracha => locale.melody_cucaracha,
      };

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final melodies = context.watch<MelodyProvider>();

    if (melodies.isPlaying) {
      return IconButton(
        tooltip: locale.stop_melody,
        icon: const Icon(Icons.stop_circle_outlined, size: _iconSize),
        onPressed: melodies.stop,
      );
    }
    return PopupMenuButton<Melody>(
      tooltip: locale.play_melody,
      icon: const Icon(Icons.queue_music, size: _iconSize),
      onSelected: melodies.play,
      itemBuilder: (_) => [
        for (final melody in Melody.values)
          PopupMenuItem(value: melody, child: Text(_melodyName(locale, melody))),
      ],
    );
  }
}
