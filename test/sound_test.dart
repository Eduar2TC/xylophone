import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xylophone/core/helpers/sound.dart';

class FakePlayer extends Fake implements AudioPlayer {
  FakePlayer({this.failOnLoad = false});

  final bool failOnLoad;
  int plays = 0;

  /// El de verdad trae uno que consulta la posición en cada fotograma.
  @override
  PositionUpdater? positionUpdater = FramePositionUpdater(
    getPosition: () async => null,
  );

  @override
  Future<void> setPlayerMode(PlayerMode mode) async {}
  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}
  @override
  Future<void> setSource(Source source) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    if (failOnLoad) throw Exception('fallo de carga');
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> resume() async => plays++;
  @override
  Future<void> dispose() async {}
}

void main() {
  late List<FakePlayer> players;

  setUp(() {
    players = [];
    Sound.createPlayer = () {
      final player = FakePlayer();
      players.add(player);
      return player;
    };
  });
  tearDown(() async {
    await Sound.dispose();
    Sound.createPlayer = AudioPlayer.new;
  });

  test('los toques durante la carga suenan y comparten el pool', () async {
    await Future.wait([Sound.playSound(1), Sound.playSound(1)]);
    expect(players, hasLength(Sound.playersPerNote));
    expect(players.map((p) => p.plays), [1, 1, 0, 0]);
  });

  test('reparte los toques por turnos entre los players', () async {
    await Sound.preload([1]);
    for (int i = 0; i < 6; i++) {
      await Sound.playSound(1);
    }
    expect(players.map((p) => p.plays), [2, 2, 1, 1]);
  });

  test('los players no consultan la posición en cada fotograma', () async {
    await Sound.preload([1]);
    expect(players.map((p) => p.positionUpdater), everyElement(isNull));
  });

  test('reintenta la carga después de un fallo', () async {
    final working = Sound.createPlayer;
    Sound.createPlayer = () => FakePlayer(failOnLoad: true);
    await Sound.playSound(1);

    Sound.createPlayer = working;
    await Sound.playSound(1);
    expect(players.first.plays, 1);
  });
}
