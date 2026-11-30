import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_design/utils/practice_sequence_generator.dart';

void main() {
  group('number calculation sequence', () {
    test('always has the requested shape and never finishes below zero', () {
      for (var seed = 0; seed < 250; seed++) {
        final sequence = generateNumberSequence(
          digits: 3,
          count: 5,
          random: Random(seed),
        );
        expect(sequence, hasLength(5));
        expect(sequence.first, inInclusiveRange(100, 999));
        expect(
          sequence.fold<int>(0, (sum, value) => sum + value),
          greaterThanOrEqualTo(0),
        );
      }
    });
  });

  group('beads sequence', () {
    test(
      'mixed mode always contains subtraction for display counts 2 to 5',
      () {
        for (var displayCount = 2; displayCount <= 5; displayCount++) {
          for (var seed = 0; seed < 100; seed++) {
            final sequence = generateBeadsSequence(
              digits: 3,
              displayCount: displayCount,
              mixed: true,
              random: Random(seed),
            );
            expect(sequence, hasLength(displayCount));
            expect(sequence.any((value) => value < 0), isTrue);
            expect(
              sequence.fold<int>(0, (sum, value) => sum + value),
              greaterThanOrEqualTo(0),
            );
          }
        }
      },
    );

    test('addition mode contains only positive values', () {
      final sequence = generateBeadsSequence(
        digits: 2,
        displayCount: 5,
        mixed: false,
        random: Random(42),
      );
      expect(sequence.every((value) => value > 0), isTrue);
      expect(operationForSequences([sequence]), 'Addition');
    });
  });
}
