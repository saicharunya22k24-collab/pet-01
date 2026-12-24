class MicrochipValidator {
  static final _iso15 = RegExp(r'^\d{15}$');
  static final _legacy10 = RegExp(r'^[A-Za-z0-9]{10}$');
  static final _legacy9 = RegExp(r'^\d{9}$');

  static String? validate(String? input) {
    final value = (input ?? '').replaceAll(RegExp(r'[\s-]'), '').trim();
    if (value.isEmpty) return null;
    if (_iso15.hasMatch(value) ||
        _legacy10.hasMatch(value) ||
        _legacy9.hasMatch(value)) {
      return null;
    }
    return 'Enter a valid 15-digit ISO or 9/10-character legacy microchip ID';
  }

  static String normalize(String input) =>
      input.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
}
