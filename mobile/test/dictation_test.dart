import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/features/voice/dictation.dart';

void main() {
  test('splits on "next"', () {
    expect(Dictation.split(' 12 King Street Newtown next 5 Smith Road Bondi '), ['12 King Street Newtown', '5 Smith Road Bondi']);
  });
  test('splits on "next stop", "then" and full stops', () {
    expect(Dictation.split('First, 4 George St. Sydney. Next stop 10 Pitt Street, then Thamel Marg Kathmandu.'),
        ['4 George St. Sydney', '10 Pitt Street', 'Thamel Marg Kathmandu']);
  });
  test('Nepali separator and filler words', () {
    expect(Dictation.split('um Lakeside Pokhara अर्को Baneshwor Kathmandu'), ['Lakeside Pokhara', 'Baneshwor Kathmandu']);
  });
  test('ignores empty pieces', () {
    expect(Dictation.split('next. next'), isEmpty);
  });
}
