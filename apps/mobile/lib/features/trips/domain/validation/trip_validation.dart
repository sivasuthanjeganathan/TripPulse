/// A failed domain rule. Screens can associate [field] with the relevant input.
final class TripValidationException implements Exception {
  const TripValidationException(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => '$field: $message';
}

void requireText(String field, String value) {
  if (value.trim().isEmpty) {
    throw TripValidationException(field, 'A non-blank value is required.');
  }
}

void requirePosition(int position) {
  if (position < 0) {
    throw const TripValidationException('position', 'Position starts at zero.');
  }
}
