import 'package:passport_mobile/hostname.dart';
import 'package:test/test.dart';


void main() {
  test('normalizes valid hostname', () {
    expect(normalizeHost(' HEALTHY.Passport.TEST '),
        'healthy.passport.test');
  });
  test('rejects missing input', () {
    expect(() => normalizeHost(null),
        throwsA(isA<FormatException>()));
  });
  test('rejects a URL rather than hostname', () {
    expect(() => normalizeHost('https://healthy.passport.test/path'),
        throwsA(isA<FormatException>()));
  });
  test('rejects raw IP and invalid label', () {
    expect(() => normalizeHost('192.0.2.10'),
        throwsA(isA<FormatException>()));
    expect(() => normalizeHost('-bad.passport.test'),
        throwsA(isA<FormatException>()));
  });
}
