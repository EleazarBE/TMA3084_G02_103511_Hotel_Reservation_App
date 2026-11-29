class BookingValidators {
  static String? validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Name is required';
    }

    if (name.length < 3) {
      return 'Name must have at least 3 characters';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Phone number is required';
    }

    if (!RegExp(r'^\d{10,11}$').hasMatch(phone)) {
      return 'Use 10 or 11 digits, numbers only';
    }

    return null;
  }

  static String? validateCheckInDate(DateTime? value) {
    if (value == null) {
      return 'Please select a check-in date';
    }

    return null;
  }

  static String? validatePolicy(bool accepted) {
    if (!accepted) {
      return 'Please accept the hotel policy';
    }

    return null;
  }
}
