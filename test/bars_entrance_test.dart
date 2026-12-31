import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/bars_entrance.dart';

void main() {
  for (final range in NoteRange.values) {
    testWidgets('las ${range.count} barras entran de grave a aguda',
        (tester) async {
      final entrance = BarsEntrance(vsync: tester, count: range.count);
      const barKey = Key('barra');
      await tester.pumpWidget(Center(
        child: SizedBox(
          width: 300,
          height: 50,
          child: GrowingBar(
            entrance: entrance,
            sound: 1,
            child: const SizedBox.expand(key: barKey),
          ),
        ),
      ));
      final left = tester.getTopLeft(find.byType(GrowingBar)).dx;
      // Al principio está escondida detrás del lateral.
      expect(tester.getTopRight(find.byKey(barKey)).dx, left);

      entrance.start();
      await tester.pump();
      final arrivals = <int>[];
      var longest = 0.0;
      for (int ms = 0; ms < 700; ms += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        longest = longest > entrance.lengthOf(1) ? longest : entrance.lengthOf(1);
        for (int sound = 1; sound <= range.count; sound++) {
          if (entrance.hasArrived(sound) && !arrivals.contains(sound)) {
            arrivals.add(sound);
          }
        }
      }
      expect(arrivals, [for (int i = 1; i <= range.count; i++) i]);
      expect(longest, inInclusiveRange(1.02, 1.05));
      expect(entrance.isCompleted, isTrue);
      expect(tester.getSize(find.byKey(barKey)), const Size(300, 50));
      expect(tester.takeException(), isNull);
      entrance.dispose();
    });
  }
}
