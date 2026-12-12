import 'package:flutter_test/flutter_test.dart';
import 'package:warmup3_form/validators.dart';

void main() {
  group('validateEmail', () {
    test('empty → error', () => expect(validateEmail(''), 'Enter an email'));
    test('no @ → error', () => expect(validateEmail('a.kz'), 'Not a valid email'));
    test('valid → null', () => expect(validateEmail(' a@b.kz '), isNull));
  });
  test('validateName rejects spaces only', () {
    expect(validateName('   '), 'Enter a name');
  });
}
