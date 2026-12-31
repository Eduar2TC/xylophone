import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class Sound {
  static const int playersPerNote = 4;

  /// Se guarda el Future para que los toques simultáneos esperen la misma carga.
  static final Map<int, Future<List<AudioPlayer>>> _playerPools = {};
  static final Map<int, int> _nextPlayer = {};

  /// Permite sustituir el player en los tests.
  @visibleForTesting
  static AudioPlayer Function() createPlayer = AudioPlayer.new;

  /// Carga las notas por adelantado para que el primer toque suene al instante.
  static Future<void> preload(Iterable<int> notes) async {
    try {
      await Future.wait(notes.map(_poolFor));
    } catch (e) {
      debugPrint('Error precargando los sonidos: $e');
    }
  }

  static Future<List<AudioPlayer>> _poolFor(int note) =>
      _playerPools[note] ??= _createPool(note);

  static Future<List<AudioPlayer>> _createPool(int note) async {
    final players = <AudioPlayer>[];
    try {
      for (int i = 0; i < playersPerNote; i++) {
        final player = createPlayer();
        players.add(player);
        // Por defecto consulta la posición en cada fotograma. En lowLatency
        // Android no avisa del final, así que seguiría haciéndolo para siempre.
        player.positionUpdater = null;
        await player.setPlayerMode(PlayerMode.lowLatency);
        // Mantiene el audio cargado después de stop().
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('audio/note$note.wav'));
      }
      return players;
    } catch (_) {
      // Permite reintentar la carga en el siguiente toque.
      _playerPools.remove(note);
      for (final player in players) {
        player.dispose().ignore();
      }
      rethrow;
    }
  }

  /// Usa los players por turnos: en lowLatency Android no avisa cuando termina
  /// un sonido, así que su estado no sirve para saber cuál está libre.
  static Future<void> playSound(int note) async {
    try {
      final players = await _poolFor(note);
      final index = _nextPlayer[note] ?? 0;
      _nextPlayer[note] = (index + 1) % players.length;

      final player = players[index];
      await player.stop();
      await player.resume();
    } catch (e) {
      debugPrint('Error reproduciendo nota $note: $e');
    }
  }

  static Future<void> dispose() async {
    final pools = _playerPools.values.toList();
    _playerPools.clear();
    _nextPlayer.clear();
    for (final pool in pools) {
      for (final player in await pool) {
        await player.dispose();
      }
    }
  }
}
