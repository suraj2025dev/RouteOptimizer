import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/features/import/import_logic.dart';

void main() {
  group('guessMapping', () {
    test('Australian courier manifest with split address columns', () {
      final m = ImportLogic.guessMapping(['Consignment', 'Customer Name', 'Address', 'Suburb', 'State', 'Postcode', 'Mobile', 'Qty']);
      expect(m, {
        'referenceNumber': 0,
        'recipientName': 1,
        'line1': 2,
        'locality': 3,
        'region': 4,
        'postcode': 5,
        'phone': 6,
        'packageCount': 7,
      });
    });

    test('single address column stays a full address', () {
      final m = ImportLogic.guessMapping(['Name', 'Delivery Address', 'Phone']);
      expect(m['fullAddress'], 1);
      expect(m.containsKey('line1'), isFalse);
    });

    test('unknown headers give nothing', () {
      expect(ImportLogic.guessMapping(['foo', 'bar']), isEmpty);
    });
  });

  test('signature ignores case, spaces and punctuation', () {
    expect(ImportLogic.signature(['Customer Name', 'Post-code']), ImportLogic.signature(['customer name ', 'POSTCODE']));
  });

  group('parseWindow', () {
    for (final (raw, want) in [
      ('9-11', '09:00-11:00'),
      ('09:30 - 11:00', '09:30-11:00'),
      ('2pm-4pm', '14:00-16:00'),
      ('9am to 1pm', '09:00-13:00'),
      ('10-2pm', '10:00-14:00'),
      ('11-9', null),
      ('lunch', null),
    ]) {
      test(raw, () => expect(ImportLogic.parseWindow(raw), want));
    }
  });

  test('rowToStop fills fields and search text', () {
    final r = ImportLogic.rowToStop(
      ['AB123', 'Jane', '12 King St', 'Newtown', 'NSW', '2042', '0400 000 000', '3', '9-11'],
      {'referenceNumber': 0, 'recipientName': 1, 'line1': 2, 'locality': 3, 'region': 4, 'postcode': 5, 'phone': 6, 'packageCount': 7, 'timeWindow': 8},
      'AU',
    );
    expect(r.search, '12 King St, Newtown, NSW, 2042');
    expect(r.fields['referenceNumber'], 'AB123');
    expect(r.fields['packageCount'], 3);
    expect(r.fields['timeWindows'], ['09:00-11:00']);
    expect((r.fields['address'] as Map)['countryCode'], 'AU');
    expect(r.lat, isNull);
  });

  test('rowToStop uses valid coordinates and ignores 0,0', () {
    final m = {'fullAddress': 0, 'lat': 1, 'lng': 2};
    expect(ImportLogic.rowToStop(['Thamel', '27.715', '85.312'], m, 'NP').lat, 27.715);
    expect(ImportLogic.rowToStop(['Thamel', '0', '0'], m, 'NP').lat, isNull);
  });

  test('cleanRows drops blank rows and stringifies cells', () {
    expect(ImportLogic.cleanRows([
      ['a', 1, null],
      ['', ' ', null],
      [' b ', 2.5, true],
    ]), [
      ['a', '1', ''],
      ['b', '2.5', 'true'],
    ]);
  });

  test('photoLinesToRows joins continuations and strips numbering', () {
    expect(ImportLogic.photoLinesToRows(['1. 12 King St', 'newtown NSW 2042', '2) Thamel Marg', ', Kathmandu', '---']), [
      ['Address'],
      ['12 King St newtown NSW 2042'],
      ['Thamel Marg, Kathmandu'],
    ]);
  });
}
