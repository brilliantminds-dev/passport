import 'package:test/test.dart';
import '../lib/expiry.dart';
void main() {
  final now = DateTime.utc(2026, 12, 19);
  test('missing expiry is unknown', () {
    expect(classifyExpiry(null, now: now),
        ExpiryStatus.unknown);
  });
  test('past expiry and exact now are expired', () {
    final past = now.subtract(const Duration(seconds: 1));
    expect(classifyExpiry(past, now: now),
        ExpiryStatus.expired);
    expect(classifyExpiry(now, now: now), ExpiryStatus.expired);
  });
  test('within and exactly thirty days are expiring', () {
    final soon = now.add(const Duration(days: 1));
    final boundary = now.add(const Duration(days: 30));
    expect(classifyExpiry(soon, now: now),
        ExpiryStatus.expiring);
    expect(classifyExpiry(boundary, now: now),
        ExpiryStatus.expiring);
  });
  test('just beyond thirty days is valid', () {
    final later = now.add(const Duration(days: 45, seconds: 1));
    expect(classifyExpiry(later, now: now), ExpiryStatus.valid);
  });
}
