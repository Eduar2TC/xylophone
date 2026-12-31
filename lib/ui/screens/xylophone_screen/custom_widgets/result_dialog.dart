import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/melody_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/share_result_button.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/star_rating.dart';
import 'package:xylophone/ui/widgets/dialog_action.dart';

/// Muestra el resultado de una melodía. Devuelve true para repetirla.
Future<bool> showResultDialog(
  BuildContext context, {
  required Melody melody,
  required String modeName,
  required int stars,
  required int mistakes,
}) async {
  final repeat = await showDialog<bool>(
    context: context,
    // Evita cerrarlo sin querer si se sigue tocando.
    barrierDismissible: false,
    builder: (context) {
      final locale = AppLocalizations.of(context)!;
      return AlertDialog(
        // En horizontal no siempre cabe entero.
        scrollable: true,
        title: Text(
          stars > 0 ? locale.lesson_done_title : locale.lesson_retry_title,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StarRating(stars: stars, size: 48),
            const SizedBox(height: 12),
            if (stars > 0)
              Text(
                locale.lesson_done_message(melodyName(locale, melody)),
                textAlign: TextAlign.center,
              ),
            Text(locale.lesson_mistakes(mistakes)),
            if (stars > 0) ...[
              const SizedBox(height: 16),
              ShareResultButton(
                melody: melody,
                modeName: modeName,
                stars: stars,
                mistakes: mistakes,
              ),
            ],
          ],
        ),
        actions: [
          DialogAction(
            label: locale.close,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          DialogAction(
            label: locale.repeat,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    },
  );
  return repeat ?? false;
}
