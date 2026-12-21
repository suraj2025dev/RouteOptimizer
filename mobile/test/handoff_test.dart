import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/features/drive/handoff.dart';

void main() {
  test('hand-off links', () {
    expect(Handoff.uriFor(NavApp.googleMaps, 27.7, 85.3).toString(), 'google.navigation:q=27.7,85.3&mode=d');
    expect(Handoff.uriFor(NavApp.waze, -33.9, 151.2).toString(), 'https://waze.com/ul?ll=-33.9,151.2&navigate=yes');
    expect(Handoff.uriFor(NavApp.here, -33.9, 151.2).toString(), 'here.directions://v1.0/mylocation/-33.9,151.2');
  });
}
