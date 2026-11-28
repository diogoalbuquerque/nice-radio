// Store review (`in_app_review`): counts real use, asks through the native
// in-app dialog, and opens the store page for the Settings button.
import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../utils/review_policy.dart';
import 'storage_service.dart';

/// Numeric Apple ID from App Store Connect. shortcut: empty until the app is
/// listed, which hides the "rate" button on iOS; fill it in at submission.
const appStoreId = '';

class ReviewService {
  final StorageService _storage;
  final InAppReview? _injected;
  final DateTime Function() _now;
  bool _suppressed = false;

  ReviewService(this._storage, {InAppReview? review, DateTime Function()? now})
      : _injected = review,
        _now = now ?? DateTime.now;

  InAppReview get _review => _injected ?? InAppReview.instance;

  /// Whether the "rate the app" button has somewhere to go.
  static bool get canOpenStore =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          (defaultTargetPlatform == TargetPlatform.iOS && appStoreId.isNotEmpty));

  /// Voice commands and the icon shortcut open the app for someone who may not
  /// be able to dismiss a dialog: no review request until the next launch.
  void suppressForSession() => _suppressed = true;

  /// Call each time audio starts.
  Future<void> recordPlay() async {
    try {
      await _storage.addReviewPlay(_now());
    } catch (_) {}
  }

  /// Call only with the app on screen and nothing else demanding attention.
  Future<void> maybeRequestReview() async {
    if (kIsWeb || _suppressed) return;
    try {
      final usage = await _storage.getReviewUsage();
      final due = shouldAskForReview(
        usageDays: usage.days,
        plays: usage.plays,
        lastAsked: usage.lastAsked,
        now: _now(),
      );
      if (!due || !await _review.isAvailable()) return;
      await _storage.setReviewAsked(_now());
      await _review.requestReview();
    } catch (_) {
      // No store on this device: never bother the person with it.
    }
  }

  Future<void> openStoreListing() async {
    try {
      await _review.openStoreListing(appStoreId: appStoreId);
    } catch (_) {}
  }
}
