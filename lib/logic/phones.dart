abstract final class PhoneNumbers {
  static const String defaultCountryCode = '55';
  static final RegExp _nonDigits = RegExp(r'\D');

  static String digits(String raw) => raw.replaceAll(_nonDigits, '');

  /// `+55` plus the national number. A 10 or 11 digit number is treated as Brazil.
  /// Returns an empty string when the number cannot be a phone.
  static String toE164(String raw) {
    var value = digits(raw);
    if (value.startsWith('00')) value = value.substring(2);
    if (value.isEmpty) return '';
    if (value.startsWith(defaultCountryCode) &&
        (value.length == 12 || value.length == 13)) {
      return '+$value';
    }
    if (value.length == 10 || value.length == 11) {
      return '+$defaultCountryCode$value';
    }
    if (value.length >= 8 && value.length <= 15) {
      return '+$value';
    }
    return '';
  }

  static bool isValid(String raw) => toE164(raw).isNotEmpty;

  static String format(String raw) {
    final value = digits(raw);
    if (value.startsWith('55') && (value.length == 12 || value.length == 13)) {
      return '+55 ${format(value.substring(2))}';
    }
    if (value.length == 11) {
      return '(${value.substring(0, 2)}) ${value.substring(2, 7)}-${value.substring(7)}';
    }
    if (value.length == 10) {
      return '(${value.substring(0, 2)}) ${value.substring(2, 6)}-${value.substring(6)}';
    }
    return value;
  }

  /// Digits for `wa.me`, without the leading plus.
  static String forWhatsApp(String raw) {
    final e164 = toE164(raw);
    if (e164.isEmpty) return '';
    return e164.substring(1);
  }
}
