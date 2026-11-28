import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:nice_radio/services/review_service.dart';
import 'package:nice_radio/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeReview implements InAppReview {
  bool available = true;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing({String? appStoreId, String? microsoftStoreId}) async => throw Exception('no store');
}

void main() {
  late _FakeReview review;
  late DateTime now;
  late ReviewService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    review = _FakeReview();
    now = DateTime(2026, 11, 1, 10);
    service = ReviewService(StorageService(), review: review, now: () => now);
  });

  Future<void> use({required int days, required int playsPerDay}) async {
    for (var d = 0; d < days; d++) {
      for (var p = 0; p < playsPerDay; p++) {
        await service.recordPlay();
      }
      now = now.add(const Duration(days: 1));
    }
  }

  test('many plays on a single day are not enough', () async {
    await use(days: 1, playsPerDay: 30);
    await service.maybeRequestReview();
    expect(review.requests, 0);
  });

  test('asks once after real use, then stays quiet', () async {
    await use(days: 3, playsPerDay: 4);
    await service.maybeRequestReview();
    await service.maybeRequestReview();
    expect(review.requests, 1);
  });

  test('an unavailable store does not spend the 120-day window', () async {
    await use(days: 3, playsPerDay: 4);
    review.available = false;
    await service.maybeRequestReview();
    review.available = true;
    await service.maybeRequestReview();
    expect(review.requests, 1);
  });

  test('never asks in a session started by voice or the icon shortcut', () async {
    await use(days: 3, playsPerDay: 4);
    service.suppressForSession();
    await service.maybeRequestReview();
    expect(review.requests, 0);
  });

  test('openStoreListing swallows a missing store', () async {
    await expectLater(service.openStoreListing(), completes);
  });
}
