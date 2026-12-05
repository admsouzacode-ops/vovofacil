abstract final class PhoneNumbers {
  static final RegExp _nonDigits = RegExp(r'\D');

  static String digits(String raw) => raw.replaceAll(_nonDigits, '');

  static bool isValid(String raw) {
    final value = digits(raw);
    if (value.length == 10 || value.length == 11) return true;
    return value.startsWith('55') && (value.length == 12 || value.length == 13);
  }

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

  /// `wa.me` needs a country code. Brazilian numbers get `55` when missing.
  static String forWhatsApp(String raw) {
    final value = digits(raw);
    if (value.isEmpty) return '';
    if (value.startsWith('55') && value.length >= 12) return value;
    if (value.length == 10 || value.length == 11) return '55$value';
    return value;
  }
}
