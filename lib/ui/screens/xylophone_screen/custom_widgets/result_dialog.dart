import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melody_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/share_result_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/star_rating.dart';
import 'package:xylophone/ui/widgets/result_button_styles.dart';

/// Muestra el resultado de una melodía. Devuelve true para repetirla.
Future<bool> showResultDialog(
  BuildContext context, {
  required Melody melody,
  required bool isFallingNotes,
  required int stars,
  required int mistakes,
}) async {
  final repeat = await showDialog<bool>(
    context: context,
    // Evita cerrarlo sin querer si se sigue tocando.
    barrierDismissible: false,
    builder: (_) => _ResultDialog(
      melody: melody,
      isFallingNotes: isFallingNotes,
      stars: stars,
      mistakes: mistakes,
    ),
  );
  return repeat ?? false;
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({
    required this.melody,
    required this.isFallingNotes,
    required this.stars,
    required this.mistakes,
  });

  final Melody melody;
  final bool isFallingNotes;
  final int stars;
  final int mistakes;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    // En horizontal hay poco alto: los botones van uno al lado del otro.
    final isLow = MediaQuery.sizeOf(context).height < 480;
    final repeatButton = FilledButton.icon(
      style: ResultButtonStyles.primary,
      onPressed: () => Navigator.of(context).pop(true),
      icon: const Icon(Icons.replay),
      label: Text(locale.repeat),
    );
    final shareButton = stars > 0
        ? ShareResultButton(
            melody: melody,
            isFallingNotes: isFallingNotes,
            stars: stars,
            mistakes: mistakes,
          )
        : null;

    return AlertDialog(
      // Por si aun así no cabe entero.
      scrollable: true,
      titlePadding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      title: Row(
        children: [
          // Lo mismo que ocupa el botón, para que el título quede centrado.
          const SizedBox(width: 48),
          Expanded(
            child: Text(
              stars > 0 ? locale.lesson_done_title : locale.lesson_retry_title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Saira',
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          IconButton(
            style: ResultButtonStyles.secondary(context),
            tooltip: locale.close,
            onPressed: () => Navigator.of(context).pop(false),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      contentPadding: EdgeInsets.fromLTRB(24, isLow ? 4 : 16, 24, 24),
      content: SizedBox(
        width: isLow ? 440 : 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StarRating(stars: stars, size: 64),
            const SizedBox(height: 8),
            if (stars > 0)
              Text(
                locale.lesson_done_message(melodyName(locale, melody)),
                textAlign: TextAlign.center,
              ),
            Text(locale.lesson_mistakes(mistakes)),
            SizedBox(height: isLow ? 12 : 24),
            if (isLow)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (shareButton != null) ...[
                    Expanded(child: shareButton),
                    const SizedBox(width: 12),
                  ],
                  Expanded(child: repeatButton),
                ],
              )
            else ...[
              SizedBox(width: double.infinity, child: repeatButton),
              if (shareButton != null) ...[
                const SizedBox(height: 8),
                shareButton,
              ],
            ],
          ],
        ),
      ),
    );
  }
}
