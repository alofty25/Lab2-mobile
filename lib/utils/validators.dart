class Validators {
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty || !value.contains('@')) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    return null;
  }

  static String? validateGamingStyle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Tell us your gaming style';
    }
    return null;
  }

  static String? validateTravelStyle(String? value) {
    return validateGamingStyle(value);
  }
}
