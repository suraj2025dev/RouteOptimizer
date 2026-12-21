import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';

class MapConfig {
  const MapConfig({required this.lightStyleUrl, required this.darkStyleUrl});
  final String lightStyleUrl;
  final String darkStyleUrl;

  /// OpenFreeMap: free vector tiles for the whole world, no key and no request limit.
  static const fallback = MapConfig(
    lightStyleUrl: 'https://tiles.openfreemap.org/styles/liberty',
    darkStyleUrl: 'https://tiles.openfreemap.org/styles/dark',
  );

  String styleFor(Brightness b) => b == Brightness.dark ? darkStyleUrl : lightStyleUrl;
}

/// The map style URLs come from the server so they can be changed without an app update. The last answer is kept on
/// the phone for offline starts.
final mapConfigProvider = FutureProvider<MapConfig>((ref) async {
  final db = ref.watch(databaseProvider);
  MapConfig parse(Map<String, dynamic> j) =>
      MapConfig(lightStyleUrl: j['lightStyleUrl'] as String, darkStyleUrl: j['darkStyleUrl'] as String);
  try {
    final j = await ref.read(apiProvider).get('/v1/map/config') as Map<String, dynamic>;
    await db.setKv('map_config', jsonEncode(j));
    return parse(j);
  } catch (_) {
    final cached = await db.getKv('map_config');
    return cached == null ? MapConfig.fallback : parse(jsonDecode(cached) as Map<String, dynamic>);
  }
});
