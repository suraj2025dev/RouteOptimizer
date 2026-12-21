import 'address.dart';

/// Short lines a driver can scan at a glance; the first line is shown bold.
/// Mirrors backend/src/RouteOptimizer.Domain/Addresses/AddressFormatter.cs. Both are tested against
/// contracts/address-format-vectors.json.
class AddressFormatter {
  static const _auStates = {
    'new south wales': 'NSW',
    'victoria': 'VIC',
    'queensland': 'QLD',
    'western australia': 'WA',
    'south australia': 'SA',
    'tasmania': 'TAS',
    'australian capital territory': 'ACT',
    'northern territory': 'NT',
  };

  static List<String> lines(Address a) {
    final line1 = _clean(a.line1);
    final line2 = _clean(a.line2);
    final locality = _clean(a.locality);
    final city = _clean(a.city);
    final region = _clean(a.region);
    final postcode = _clean(a.postcode);
    final out = <String>[];
    void add(String s) {
      if (s.isNotEmpty) out.add(s);
    }

    if (_clean(a.countryCode).toUpperCase() == 'AU') {
      add(line1);
      add(line2);
      final suburb = locality.isNotEmpty ? locality : city;
      add(_join(' ', [suburb.toUpperCase(), _auStates[region.toLowerCase()] ?? region.toUpperCase(), postcode]));
    } else {
      add(line1);
      add(line2);
      add(_join(', ', [locality, locality.toLowerCase() == city.toLowerCase() ? '' : city]));
      add(_join(' ', [region, postcode]));
    }
    return out.isEmpty ? [''] : out;
  }

  static String singleLine(Address a) => lines(a).where((l) => l.isNotEmpty).join(', ');

  static String _clean(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String _join(String sep, List<String> parts) => parts.where((p) => p.isNotEmpty).join(sep);
}
