import 'package:flutter/material.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';
import 'package:xylophone/providers/lesson_provider.dart';

/// Estrellas conseguidas en una práctica.
class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.stars, required this.size});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context)!.lesson_stars(stars),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < LessonProvider.maxStars; i++)
            Icon(
              i < stars ? Icons.star : Icons.star_border,
              size: size,
              color: const Color(0xffffc107),
            ),
        ],
      ),
    );
  }
}
