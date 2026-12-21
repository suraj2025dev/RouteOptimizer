import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/core/address/address.dart';
import 'package:route_optimizer/core/address/address_formatter.dart';

void main() {
  final vectors = jsonDecode(File('../contracts/address-format-vectors.json').readAsStringSync()) as Map<String, dynamic>;
  for (final c in (vectors['cases'] as List).cast<Map<String, dynamic>>()) {
    test('address format: ${c['name']}', () {
      final a = Address.fromJson(c['address'] as Map<String, dynamic>);
      expect(AddressFormatter.lines(a), (c['lines'] as List).cast<String>());
      expect(AddressFormatter.singleLine(a), c['single']);
    });
  }
}
