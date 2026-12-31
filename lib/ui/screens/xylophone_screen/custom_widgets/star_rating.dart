import 'package:flutter/material.dart';
import 'package:xylophone/core/helpers/star_records.dart';
import 'package:xylophone/core/l10n/arb_output/generated/app_localizations.dart';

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
          for (int i = 0; i < maxStars; i++)
            Icon(
              i < stars ? Icons.star_rounded : Icons.star_border_rounded,
              size: size,
              color: const Color(0xffffc107),
            ),
        ],
      ),
    );
  }
}
