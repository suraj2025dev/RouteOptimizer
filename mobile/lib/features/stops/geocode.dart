import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/address/address.dart';
import '../../core/api/api_client.dart';
import '../../providers.dart';

class GeocodeResult {
  GeocodeResult({required this.label, required this.lines, required this.address, required this.lat, required this.lng, required this.locationStatus, this.name});
  final String label;
  final String? name;
  final List<String> lines;
  final Address address;
  final double lat;
  final double lng;

  /// exact (house-level) or approximate (street or area: the driver should confirm the pin).
  final String locationStatus;

  factory GeocodeResult.fromJson(Map<String, dynamic> j) => GeocodeResult(
        label: j['label'] as String,
        name: j['name'] as String?,
        lines: (j['lines'] as List).cast<String>(),
        address: Address.fromJson(j['address'] as Map<String, dynamic>),
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        locationStatus: j['locationStatus'] as String,
      );
}

/// Address search through the server (which runs OpenStreetMap search for Nepal and Australia).
class Geocoder {
  Geocoder(this.ref);
  final Ref ref;

  ApiClient get _api => ref.read(apiProvider);

  Future<List<GeocodeResult>> search(String text) async {
    final pos = ref.read(positionProvider).value;
    final res = await _api.get('/v1/geocode/search', query: {
      'q': text,
      'limit': 6,
      if (pos != null) 'lat': pos.lat,
      if (pos != null) 'lng': pos.lng,
    }) as Map<String, dynamic>;
    return (res['results'] as List).map((e) => GeocodeResult.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<GeocodeResult?> reverse(double lat, double lng) async {
    final res = await _api.get('/v1/geocode/reverse', query: {'lat': lat, 'lng': lng}) as Map<String, dynamic>;
    final r = res['result'];
    return r == null ? null : GeocodeResult.fromJson(r as Map<String, dynamic>);
  }
}

final geocoderProvider = Provider((ref) => Geocoder(ref));
