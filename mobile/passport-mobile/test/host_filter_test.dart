
import 'dart:ffi';

import 'package:test/test.dart';
import 'package:passport_mobile/host_filter.dart';
void main() {
  test('selects hosts by the supplied predicate', () {
    expect(selectHosts(['a.test', 'b.test'],
            (h) => h.startsWith('b')), ['b.test']);
  });
  test('returns an empty list for no matches', () {
    expect(selectHosts(['a.test'], (_) => false), isEmpty);
  });
  test('empty input stays empty', () {
    expect(selectHosts([], (_) => true), isEmpty);
  });
  test("null safety input check returns empty list", (){
    expect(selectHosts(null, (_) => true ), isEmpty);
  });
  test('preserves order, duplicates and original input', () {
    final hosts = ['b.test', 'a.test', 'b.test'];
    final copy = selectHosts(hosts, (_) => true);
    expect(hosts.toSet().length,copy.toSet().length);
    expect(copy, ['b.test', 'a.test', 'b.test']);
    expect(identical(copy, hosts), isFalse);
    copy.clear();
    expect(hosts, ['b.test', 'a.test', 'b.test']);
  });
}