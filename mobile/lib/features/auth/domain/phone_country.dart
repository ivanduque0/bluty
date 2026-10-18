/// The country picked in the login's code selector. The backend stores every
/// phone in E.164 (`+584121234567`), so the app sends the number with its code.
class PhoneCountry {
  const PhoneCountry({required this.isoCode, required this.dialCode});

  /// ISO 3166-1 alpha-2, e.g. "VE".
  final String isoCode;

  /// Without the "+", e.g. "58".
  final String dialCode;

  /// The default: Bluty runs in Venezuela.
  static const PhoneCountry fallback = PhoneCountry(
    isoCode: 'VE',
    dialCode: '58',
  );

  /// The typed number with the country code, digits only. Venezuelans write
  /// their number with a 0 in front (0412…) that isn't part of it once the
  /// code goes first, so it's dropped. Empty input stays empty, so the login
  /// still reports it as an invalid phone.
  String toE164(String typed) {
    var digits = typed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (isoCode == 'VE' && digits.startsWith('0')) digits = digits.substring(1);
    return '+$dialCode$digits';
  }
}
