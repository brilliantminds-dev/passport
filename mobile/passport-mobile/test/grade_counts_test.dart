import 'package:test/test.dart';
import 'package:passport_mobile/grade_counts.dart';
void main() {
  test('counts reported grades and unknowns', () {
    expect(gradeCounts(['A', 'B', 'A', null]),
        {'A': 2, 'B': 1, 'unknown': 1});
  });
  test('empty list has no counts', () {
    expect(gradeCounts([]), isEmpty);
  });
  test('all missing grades count as unknown', () {
    expect(gradeCounts([null, null]), {'unknown': 2});
  });
  test('does not modify input or combine distinct grades', () {
    final grades = <String?>['A+', 'A', 'A+', null];
    expect(gradeCounts(grades),
        {'A+': 2, 'A': 1, 'unknown': 1});
    expect(grades, ['A+', 'A', 'A+', null]);
  });
}
