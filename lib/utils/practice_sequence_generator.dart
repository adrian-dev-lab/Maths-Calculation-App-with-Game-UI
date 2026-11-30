import 'dart:math';

List<int> generateNumberSequence({
  required int digits,
  required int count,
  Random? random,
}) {
  assert(digits > 0);
  assert(count > 0);
  final rng = random ?? Random();
  final minValue = pow(10, digits - 1).toInt();
  final maxValue = pow(10, digits).toInt() - 1;

  int nextValue({required bool canBeNegative}) {
    var value = rng.nextInt(maxValue - minValue + 1) + minValue;
    if (canBeNegative && rng.nextDouble() < 0.4) value = -value;
    return value;
  }

  final sequence = <int>[nextValue(canBeNegative: false)];
  var runningTotal = sequence.first;
  for (var index = 1; index < count; index++) {
    var attempts = 0;
    late int value;
    do {
      value = nextValue(canBeNegative: true);
      attempts++;
    } while (runningTotal + value < 0 && attempts < 100);
    if (runningTotal + value < 0) value = value.abs();
    sequence.add(value);
    runningTotal += value;
  }
  return sequence;
}

List<int> generateBeadsSequence({
  required int digits,
  required int displayCount,
  required bool mixed,
  Random? random,
}) {
  assert(digits > 0);
  assert(displayCount > 0);
  assert(!mixed || displayCount > 1);
  final rng = random ?? Random();
  final minValue = digits == 1 ? 1 : pow(10, digits - 1).toInt();
  final maxValue = pow(10, digits).toInt() - 1;
  final forcedNegativeIndex = mixed ? 1 + rng.nextInt(displayCount - 1) : -1;
  final sequence = <int>[];
  var runningTotal = 0;

  for (var index = 0; index < displayCount; index++) {
    var value = minValue + rng.nextInt(maxValue - minValue + 1);
    final shouldSubtract =
        mixed &&
        index > 0 &&
        (index == forcedNegativeIndex ||
            (index > forcedNegativeIndex && rng.nextBool()));
    if (shouldSubtract && runningTotal >= minValue) {
      final maximumSubtraction = min(runningTotal, maxValue);
      value = -(minValue + rng.nextInt(maximumSubtraction - minValue + 1));
    }
    sequence.add(value);
    runningTotal += value;
  }
  return sequence;
}

String operationForSequences(Iterable<List<int>> sequences) =>
    sequences.any((sequence) => sequence.any((value) => value < 0))
    ? 'Mixed'
    : 'Addition';
