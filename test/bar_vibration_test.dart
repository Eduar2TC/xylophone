import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/bar_vibration.dart';

/// Lo que tarda un sonido en bajar al 5 % de su volumen máximo.
Duration measureFadeOut(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  final channels = data.getUint16(22, Endian.little);
  final sampleRate = data.getUint32(24, Endian.little);
  var start = 12;
  while (String.fromCharCodes(bytes, start, start + 4) != 'data') {
    start += 8 + data.getUint32(start + 4, Endian.little);
  }
  start += 8;

  final window = sampleRate ~/ 50; // 20 ms
  final volumes = <double>[];
  for (int from = start;
      from + window * channels * 2 <= bytes.length;
      from += window * channels * 2) {
    var sum = 0.0;
    for (int i = 0; i < window; i++) {
      final sample = data.getInt16(from + i * channels * 2, Endian.little);
      sum += sample * sample;
    }
    volumes.add(math.sqrt(sum / window));
  }
  final loudest = volumes.reduce(math.max);
  final peak = volumes.indexOf(loudest);
  final end = volumes.indexWhere((v) => v < loudest * 0.05, peak);
  return Duration(milliseconds: (end - peak) * 20);
}

void main() {
  const size = Size(300, 90);

  test('cada barra vibra lo que dura su sonido', () {
    expect(noteFadeOut, hasLength(noteList.length));
    for (int i = 0; i < noteFadeOut.length; i++) {
      final measured = measureFadeOut('assets/audio/note${i + 1}.wav');
      expect(
        (measured - noteFadeOut[i]).inMilliseconds.abs(),
        lessThanOrEqualTo(40),
        reason: 'nota ${i + 1}: $measured',
      );
    }
  });

  test('se dobla como una lámina apoyada en dos soportes', () {
    double shape(double t) => BarVibration.bendingShape(t);
    expect(shape(0.5), closeTo(1, 0.001));
    expect(shape(0.224), closeTo(0, 0.01));
    expect(shape(0.776), closeTo(0, 0.01));
    expect(shape(0), lessThan(-1));
    expect(shape(1), closeTo(shape(0), 0.01));
  });

  testWidgets('empieza fuerte, se apaga y vuelve a su sitio', (tester) async {
    final vibration = BarVibration(sound: 1, vsync: tester);
    addTearDown(vibration.dispose);

    /// Lo máximo que se mueve el centro durante [frames] fotogramas.
    Future<double> strongest(int frames) async {
      var result = 0.0;
      for (int i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        result = math.max(result, vibration.offsetAt(150, size).abs());
      }
      return result;
    }

    expect(vibration.offsetAt(150, size), 0);
    vibration.strike();
    await tester.pump();
    final start = await strongest(12);
    await strongest(30);
    final later = await strongest(12);
    expect(start, inInclusiveRange(2, 3));
    expect(later, inExclusiveRange(0, start / 2));

    // Otro golpe le devuelve la fuerza.
    vibration.strike();
    await tester.pump();
    expect(await strongest(12), closeTo(start, 0.1));

    await tester.pumpAndSettle();
    expect(vibration.isActive, isFalse);
    expect(vibration.offsetAt(150, size), 0);
  });
}
