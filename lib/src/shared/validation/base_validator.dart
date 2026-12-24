/// Shared validation helpers for Twilio request inputs.
class BaseValidator {
  static final RegExp _e164Regex = RegExp(r'^\+[1-9]\d{1,14}$');

  /// Validates that [number] is a non-empty E.164 phone number.
  void validatePhoneNumber(String number, {String field = 'Twilio'}) {
    if (!_e164Regex.hasMatch(number)) {
      throw FormatException('Input $field number is invalid: $number');
    }
  }

  /// Validates that [date] is ISO-8601 and at least 15 minutes in the future.
  void validateDateTime(String date) {
    final DateTime? inputDateTime = DateTime.tryParse(date);
    if (inputDateTime == null) {
      throw FormatException('Invalid date time format: $date');
    }
    if (!_isFifteenMinutesAfterCurrentTime(inputDateTime)) {
      throw FormatException(
          'Date and time must be a minimum 15 minutes after current time');
    }
  }

  bool _isFifteenMinutesAfterCurrentTime(DateTime inputDateTime) {
    final DateTime fifteenMinutesLater =
        DateTime.now().add(const Duration(minutes: 15));
    return inputDateTime.isAfter(fifteenMinutesLater);
  }
}
