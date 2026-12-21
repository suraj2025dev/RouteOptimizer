import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/features/stops/label_parser.dart';

void main() {
  test('Australian label with To and From blocks', () {
    final r = LabelParser.parse([
      'EXPRESS POST',
      'TO:',
      'Jane Citizen',
      'Unit 4, 12 King Street',
      'Newtown NSW 2042',
      'Ph: 0412 345 678',
      'FROM: Acme Pty Ltd',
      '1 Warehouse Rd Botany NSW 2019',
      '33AB1234567801',
    ]);
    expect(r.name, 'Jane Citizen');
    expect(r.phone, '0412345678');
    expect(r.addressText, 'Unit 4, 12 King Street, Newtown NSW 2042');
    expect(r.reference, '33AB1234567801');
  });

  test('Nepali label without markers', () {
    final r = LabelParser.parse([
      'Ram Shrestha',
      'Thamel Marg, Ward 26',
      'Kathmandu',
      '9841234567',
      'Order: NP-55821',
    ]);
    expect(r.name, 'Ram Shrestha');
    expect(r.phone, '9841234567');
    expect(r.reference, 'NP-55821');
    expect(r.addressText, 'Thamel Marg, Ward 26, Kathmandu');
  });

  test('nothing recognisable still returns the text', () {
    final r = LabelParser.parse(['hello world']);
    expect(r.addressText, 'hello world');
    expect(r.name, isNull);
    expect(r.stopFields, isEmpty);
  });
}
