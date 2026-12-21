import 'dart:convert';

/// A structured postal address; the same fields as the server's Address.
class Address {
  const Address({
    this.line1 = '',
    this.line2 = '',
    this.locality = '',
    this.city = '',
    this.region = '',
    this.postcode = '',
    this.countryCode = '',
  });

  final String line1;
  final String line2;
  final String locality;
  final String city;
  final String region;
  final String postcode;
  final String countryCode;

  bool get isEmpty => [line1, line2, locality, city, region, postcode].every((s) => s.trim().isEmpty);

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        line1: (j['line1'] ?? '') as String,
        line2: (j['line2'] ?? '') as String,
        locality: (j['locality'] ?? '') as String,
        city: (j['city'] ?? '') as String,
        region: (j['region'] ?? '') as String,
        postcode: (j['postcode'] ?? '') as String,
        countryCode: (j['countryCode'] ?? '') as String,
      );

  factory Address.decode(String s) {
    try {
      return Address.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return const Address();
    }
  }

  Map<String, dynamic> toJson() => {
        'line1': line1.trim(),
        'line2': line2.trim(),
        'locality': locality.trim(),
        'city': city.trim(),
        'region': region.trim(),
        'postcode': postcode.trim(),
        'countryCode': countryCode.trim().toUpperCase(),
      };

  String encode() => jsonEncode(toJson());

  Address copyWith({String? line1, String? line2, String? locality, String? city, String? region, String? postcode, String? countryCode}) =>
      Address(
        line1: line1 ?? this.line1,
        line2: line2 ?? this.line2,
        locality: locality ?? this.locality,
        city: city ?? this.city,
        region: region ?? this.region,
        postcode: postcode ?? this.postcode,
        countryCode: countryCode ?? this.countryCode,
      );
}
