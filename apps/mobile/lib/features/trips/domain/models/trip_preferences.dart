/// Storage keys are stable across display changes and enum reordering.
enum TransportMode {
  car('car'),
  van('van'),
  bus('bus'),
  train('train'),
  motorcycle('motorcycle');

  const TransportMode(this.storageKey);
  final String storageKey;
}

enum BudgetLevel {
  low('low'),
  medium('medium'),
  premium('premium');

  const BudgetLevel(this.storageKey);
  final String storageKey;
}

enum TravelPace {
  relaxed('relaxed'),
  balanced('balanced'),
  packed('packed');

  const TravelPace(this.storageKey);
  final String storageKey;
}

enum TravelInterest {
  beaches('beaches'),
  temples('temples'),
  heritage('heritage'),
  nature('nature'),
  wildlife('wildlife'),
  waterfalls('waterfalls'),
  hiking('hiking'),
  food('food'),
  viewpoints('viewpoints'),
  adventure('adventure'),
  familyFriendly('family_friendly'),
  budgetFriendly('budget_friendly');

  const TravelInterest(this.storageKey);
  final String storageKey;
}

/// Missing budget or pace means the traveller has expressed no preference.
final class TripPreferences {
  TripPreferences({
    this.budget,
    this.pace,
    Set<TravelInterest> interests = const {},
  }) : interests = Set.unmodifiable(interests);

  final BudgetLevel? budget;
  final TravelPace? pace;
  final Set<TravelInterest> interests;

  TripPreferences copyWith({
    BudgetLevel? Function()? budget,
    TravelPace? Function()? pace,
    Set<TravelInterest>? interests,
  }) => TripPreferences(
    budget: budget == null ? this.budget : budget(),
    pace: pace == null ? this.pace : pace(),
    interests: interests ?? this.interests,
  );

  @override
  bool operator ==(Object other) =>
      other is TripPreferences &&
      budget == other.budget &&
      pace == other.pace &&
      interests.length == other.interests.length &&
      interests.containsAll(other.interests);

  @override
  int get hashCode =>
      Object.hash(budget, pace, Object.hashAllUnordered(interests));
}
