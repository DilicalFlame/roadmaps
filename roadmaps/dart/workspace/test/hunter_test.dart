import 'package:hunter/hunter.dart';
import 'package:test/test.dart';

void main() {
  test('words splits and lower cases', () {
    expect(words('Arise, Hunter! Rank 1.'), ['arise', 'hunter', 'rank']);
  });

  test('words of an empty string is empty', () {
    expect(words(''), isEmpty);
  });
}
