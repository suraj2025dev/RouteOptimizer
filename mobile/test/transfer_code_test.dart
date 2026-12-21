import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/features/transfer/transfer_screens.dart';

void main() {
  test('reads codes from links, app links and typing', () {
    expect(transferCodeFrom('https://api.example.com/t/ABCD2345'), 'ABCD2345');
    expect(transferCodeFrom('routeoptimizer://transfer/abcd2345'), 'ABCD2345');
    expect(transferCodeFrom(' abcd-2345 '), 'ABCD2345');
    expect(transferCodeFrom('hello'), isNull);
    expect(transferCodeFrom('ABCD0001'), isNull); // 0 and 1 are never in a code
  });
}
