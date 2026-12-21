import '../../core/address/address.dart';

/// Stop fields a manifest column can fill. Same list as the server's ImportableStopFields.
const importFields = <String, String>{
  'fullAddress': 'Full address (one column)',
  'line1': 'Street address',
  'line2': 'Unit / building / landmark',
  'locality': 'Suburb / area',
  'city': 'City / municipality',
  'region': 'State / district',
  'postcode': 'Postcode',
  'recipientName': 'Recipient name',
  'phone': 'Phone',
  'notes': 'Notes',
  'referenceNumber': 'Reference / parcel ID',
  'packageCount': 'Number of parcels',
  'timeWindow': 'Arrival window (e.g. 9-11 or 09:00-11:00)',
  'lat': 'Latitude',
  'lng': 'Longitude',
};

/// Pure helpers for importing manifests; tested in test/import_logic_test.dart.
class ImportLogic {
  /// The header row as a stable key: lower case, letters and digits only, joined with |.
  static String signature(List<String> header) =>
      header.map((h) => h.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u0900-\u097f]'), '')).join('|');

  static const _guesses = <String, List<String>>{
    'referenceNumber': ['ref', 'reference', 'parcel', 'parcelid', 'tracking', 'trackingnumber', 'consignment', 'connote', 'orderno', 'order', 'awb', 'id'],
    'recipientName': ['name', 'recipient', 'customer', 'customername', 'receiver', 'contact', 'consignee'],
    'phone': ['phone', 'mobile', 'tel', 'telephone', 'contactnumber', 'phoneno', 'mobileno'],
    'fullAddress': ['address', 'fulladdress', 'deliveryaddress', 'shippingaddress', 'destination'],
    'line1': ['street', 'streetaddress', 'address1', 'addressline1', 'line1', 'tole'],
    'line2': ['address2', 'addressline2', 'line2', 'unit', 'building', 'landmark', 'apartment'],
    'locality': ['suburb', 'locality', 'area', 'ward', 'neighbourhood', 'neighborhood'],
    'city': ['city', 'town', 'municipality'],
    'region': ['state', 'region', 'district', 'province'],
    'postcode': ['postcode', 'postalcode', 'zip', 'zipcode', 'pin'],
    'notes': ['notes', 'note', 'instructions', 'comment', 'comments', 'remarks'],
    'packageCount': ['qty', 'quantity', 'parcels', 'pieces', 'packages', 'count', 'items'],
    'timeWindow': ['window', 'timewindow', 'deliverywindow', 'time', 'slot'],
    'lat': ['lat', 'latitude'],
    'lng': ['lng', 'lon', 'long', 'longitude'],
  };

  /// Guesses a field for each column from its header. Each field is used at most once.
  static Map<String, int> guessMapping(List<String> header) {
    final keys = signature(header).split('|');
    final mapping = <String, int>{};
    for (final entry in _guesses.entries) {
      for (var i = 0; i < keys.length; i++) {
        if (mapping.containsValue(i)) continue;
        if (entry.value.contains(keys[i])) {
          mapping[entry.key] = i;
          break;
        }
      }
    }
    // With separate street columns, "address" is the street line, not a full address.
    if (mapping.containsKey('fullAddress') && (mapping.containsKey('locality') || mapping.containsKey('postcode') || mapping.containsKey('city'))) {
      mapping['line1'] ??= mapping.remove('fullAddress')!;
      mapping.remove('fullAddress');
    }
    return mapping;
  }

  /// Does this mapping give enough to place a stop?
  static bool isUsable(Map<String, int> m) => m.containsKey('fullAddress') || m.containsKey('line1') || (m.containsKey('lat') && m.containsKey('lng'));

  /// "9-11", "9:30-11", "09:00 - 11:00", "9am-11am", "2pm-4pm" → "09:00-11:00". Returns null if not understood.
  static String? parseWindow(String raw) {
    final m = RegExp(r'^\s*(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)?\s*(?:-|–|to)\s*(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)?\s*$', caseSensitive: false)
        .firstMatch(raw);
    if (m == null) return null;
    int h(String hh, String? ap) {
      var v = int.parse(hh);
      if (ap?.toLowerCase() == 'pm' && v < 12) v += 12;
      if (ap?.toLowerCase() == 'am' && v == 12) v = 0;
      return v;
    }

    final endAp = m[6];
    final startAp = m[3] ?? (endAp != null && int.parse(m[1]!) <= int.parse(m[4]!) ? endAp : null);
    final sh = h(m[1]!, startAp), eh = h(m[4]!, endAp);
    final sm = int.parse(m[2] ?? '0'), em = int.parse(m[5] ?? '0');
    if (sh > 23 || eh > 24 || sm > 59 || em > 59) return null;
    final s = sh * 60 + sm, e = eh * 60 + em;
    if (e <= s) return null;
    String f(int x) => '${(x ~/ 60).toString().padLeft(2, '0')}:${(x % 60).toString().padLeft(2, '0')}';
    return '${f(s)}-${f(e)}';
  }

  /// One data row → the stop fields it gives, plus the text to search for its position.
  static ({Map<String, Object?> fields, String search, double? lat, double? lng}) rowToStop(List<String> row, Map<String, int> m, String countryCode) {
    String cell(String f) => m[f] != null && m[f]! < row.length ? row[m[f]!].trim() : '';
    final full = cell('fullAddress');
    final address = Address(
      line1: full.isNotEmpty ? full : cell('line1'),
      line2: cell('line2'),
      locality: cell('locality'),
      city: cell('city'),
      region: cell('region'),
      postcode: cell('postcode'),
      countryCode: countryCode,
    );
    final lat = double.tryParse(cell('lat')), lng = double.tryParse(cell('lng'));
    final validPos = lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180 && !(lat == 0 && lng == 0);
    final count = int.tryParse(cell('packageCount'));
    final window = parseWindow(cell('timeWindow'));
    final fields = <String, Object?>{
      'address': address.toJson(),
      if (cell('recipientName').isNotEmpty) 'recipientName': _cap(cell('recipientName'), 120),
      if (cell('phone').isNotEmpty) 'phone': _cap(cell('phone'), 40),
      if (cell('notes').isNotEmpty) 'notes': _cap(cell('notes'), 2000),
      if (cell('referenceNumber').isNotEmpty) 'referenceNumber': _cap(cell('referenceNumber'), 80),
      if (count != null && count >= 1 && count <= 999) 'packageCount': count,
      if (window != null) 'timeWindows': [window],
    };
    final search = [full.isNotEmpty ? full : cell('line1'), cell('locality'), cell('city'), cell('region'), cell('postcode')]
        .where((s) => s.isNotEmpty)
        .join(', ');
    return (fields: fields, search: search, lat: validPos ? lat : null, lng: validPos ? lng : null);
  }

  /// Rows from a parser (any cell types) → trimmed strings, dropping rows that are entirely blank.
  static List<List<String>> cleanRows(List<dynamic> raw) => [
        for (final r in raw)
          if (r is List)
            if (r.any((c) => c != null && c.toString().trim().isNotEmpty)) [for (final c in r) c == null ? '' : c.toString().trim()],
      ];

  /// Text lines read from a photo of a printed list → one-column rows (header "Address").
  /// Joins a line onto the previous one when it looks like a continuation (starts lower case or with a comma),
  /// and drops lines with no letters or digits.
  static List<List<String>> photoLinesToRows(List<String> lines) {
    final out = <String>[];
    for (final raw in lines) {
      final l = raw.trim().replaceFirst(RegExp(r'^\s*(\d{1,3}[.)]|[-•*])\s+'), '');
      if (!RegExp(r'[A-Za-z0-9\u0900-\u097f]').hasMatch(l)) continue;
      if (out.isNotEmpty && (l.startsWith(',') || RegExp(r'^[a-z]').hasMatch(l))) {
        out[out.length - 1] = '${out.last}${l.startsWith(',') ? '' : ' '}$l';
      } else {
        out.add(l);
      }
    }
    return [
      ['Address'],
      for (final l in out) [l],
    ];
  }

  static String _cap(String s, int n) => s.length <= n ? s : s.substring(0, n);
}
