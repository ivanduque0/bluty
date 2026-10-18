import 'package:bluty/features/auth/domain/phone_country.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const colombia = PhoneCountry(isoCode: 'CO', dialCode: '57');

  test('Venezuela is the default', () {
    expect(PhoneCountry.fallback.isoCode, 'VE');
    expect(PhoneCountry.fallback.dialCode, '58');
  });

  test('adds the country code to the number', () {
    expect(PhoneCountry.fallback.toE164('412 123-4567'), '+584121234567');
    expect(colombia.toE164('300 123 4567'), '+573001234567');
  });

  test('drops the Venezuelan leading 0', () {
    expect(PhoneCountry.fallback.toE164('0412-123-4567'), '+584121234567');
  });

  test('keeps a leading 0 for other countries', () {
    expect(colombia.toE164('0300'), '+570300');
  });

  test('sends nothing but the code when the number is empty', () {
    expect(PhoneCountry.fallback.toE164('  '), '');
  });
}
