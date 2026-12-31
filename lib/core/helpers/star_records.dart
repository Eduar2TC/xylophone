import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';

/// Máximo de estrellas que da una melodía.
const int maxStars = 3;

/// Mejor resultado guardado de cada melodía en un modo de juego.
class StarRecords {
  StarRecords(this._keyPrefix);

  final String _keyPrefix;
  final Map<Melody, int> _best = {};

  /// Mejor resultado de [melody], o null si nunca consiguió estrellas.
  int? operator [](Melody melody) => _best[melody];

  Future<void> load() async {
    final prefs = await PrefsHelper.prefs;
    for (final melody in Melody.values) {
      final saved = prefs.getInt('$_keyPrefix${melody.name}');
      if (saved != null) _best[melody] = saved;
    }
  }

  /// Guarda [stars] solo si mejora el resultado anterior.
  Future<void> save(Melody melody, int stars) async {
    if (stars <= (_best[melody] ?? 0)) return;
    _best[melody] = stars;
    await (await PrefsHelper.prefs).setInt('$_keyPrefix${melody.name}', stars);
  }
}
