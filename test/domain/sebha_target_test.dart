import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_target.dart';

void main() {
  group('SebhaTarget', () {
    test('the chips read 33, 99, 100 then open, right to left', () {
      expect(
        SebhaTarget.options.map((SebhaTarget t) => t.label).toList(),
        <String>['33', '99', '100', '∞'],
      );
    });

    test('a fixed target lights one bead per count and then stops', () {
      expect(SebhaTarget.fixed33.progress(0), 0);
      expect(SebhaTarget.fixed33.progress(5), 5);
      expect(SebhaTarget.fixed33.progress(33), 33);
      expect(SebhaTarget.fixed33.progress(40), 33);
      expect(SebhaTarget.fixed99.progress(41), 41);
    });

    test('open counting wraps every 33', () {
      expect(SebhaTarget.freeTarget.progress(0), 0);
      expect(SebhaTarget.freeTarget.progress(1), 1);
      expect(SebhaTarget.freeTarget.progress(32), 32);
      expect(SebhaTarget.freeTarget.progress(33), 33);
      expect(SebhaTarget.freeTarget.progress(34), 1);
      expect(SebhaTarget.freeTarget.progress(66), 33);
    });

    test('open counting draws a 33-stone strand', () {
      expect(SebhaTarget.freeTarget.beadCount, 33);
      expect(SebhaTarget.fixed99.beadCount, 99);
    });

    test('reads back the chips and any count the owner picked', () {
      expect(SebhaTarget.tryParse('free'), SebhaTarget.freeTarget);
      expect(SebhaTarget.tryParse(33), SebhaTarget.fixed33);
      expect(SebhaTarget.tryParse('99'), SebhaTarget.fixed99);
      expect(SebhaTarget.tryParse(100), SebhaTarget.fixed100);
      // A dhikr the owner added can be counted to any number they typed.
      expect(SebhaTarget.tryParse(7), const SebhaTarget.fixed(7));
      expect(SebhaTarget.tryParse('40'), const SebhaTarget.fixed(40));
      expect(SebhaTarget.tryParse(0), isNull);
      expect(SebhaTarget.tryParse(-3), isNull);
      expect(SebhaTarget.tryParse('lots'), isNull);
      expect(SebhaTarget.tryParse(null), isNull);
    });

    test('writes the same value the web app stores', () {
      expect(SebhaTarget.fixed33.storageValue, '33');
      expect(SebhaTarget.fixed99.storageValue, '99');
      expect(SebhaTarget.fixed100.storageValue, '100');
      expect(SebhaTarget.freeTarget.storageValue, 'free');
    });

    test('two targets with the same count are equal', () {
      expect(const SebhaTarget.fixed(33), SebhaTarget.fixed33);
      expect(const SebhaTarget.fixed(33), isNot(SebhaTarget.fixed99));
    });
  });
}
