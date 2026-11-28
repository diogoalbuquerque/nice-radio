// When to ask for a store review. Pure, so the thresholds are testable.
const reviewMinUsageDays = 3;
const reviewMinPlays = 10;
const reviewMinInterval = Duration(days: 120);

/// The stores never say whether the dialog was shown, so [lastAsked] is when
/// it was last *requested*.
bool shouldAskForReview({
  required int usageDays,
  required int plays,
  required DateTime? lastAsked,
  required DateTime now,
}) =>
    usageDays >= reviewMinUsageDays &&
    plays >= reviewMinPlays &&
    (lastAsked == null || now.difference(lastAsked) >= reviewMinInterval);
