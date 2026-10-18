import 'package:bluty/features/home/domain/profile.dart';
import 'package:flutter_test/flutter_test.dart';

ProfileUser _user(String fullName) =>
    ProfileUser(id: 'u1', fullName: fullName, phone: '+584121234567');

void main() {
  test('the first name and initials come from the full name', () {
    final user = _user('  María   Pérez Gómez ');

    expect(user.firstName, 'María');
    expect(user.initials, 'MP');
  });

  test('a single name gives one initial', () {
    expect(_user('maría').initials, 'M');
  });
}
