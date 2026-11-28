import 'package:flutter_test/flutter_test.dart';
import 'package:nice_radio/utils/review_policy.dart';

void main() {
  final now = DateTime(2026, 11, 28);

  bool ask({int days = 3, int plays = 10, DateTime? lastAsked}) =>
      shouldAskForReview(usageDays: days, plays: plays, lastAsked: lastAsked, now: now);

  test('asks only once both usage thresholds are met', () {
    expect(ask(), isTrue);
    expect(ask(days: 2), isFalse);
    expect(ask(plays: 9), isFalse);
  });

  test('waits 120 days between requests', () {
    expect(ask(lastAsked: now.subtract(const Duration(days: 119))), isFalse);
    expect(ask(lastAsked: now.subtract(const Duration(days: 120))), isTrue);
  });
}
