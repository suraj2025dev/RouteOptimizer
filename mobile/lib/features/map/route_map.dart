import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../data/db/database.dart';
import '../../providers.dart';
import 'map_config.dart';

/// The route's stops on the map, numbered in route order. Tapping a number opens the stop.
class RouteMap extends ConsumerStatefulWidget {
  const RouteMap({super.key, required this.stops, required this.onStopTap});
  final List<StopRow> stops;
  final void Function(StopRow stop) onStopTap;

  @override
  ConsumerState<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends ConsumerState<RouteMap> {
  MapLibreMapController? _map;
  bool _styleReady = false;

  @override
  void didUpdateWidget(covariant RouteMap old) {
    super.didUpdateWidget(old);
    if (_styleReady) _draw(fit: false);
  }

  Future<void> _draw({required bool fit}) async {
    final map = _map;
    if (map == null) return;
    await map.clearCircles();
    await map.clearSymbols();
    final located = [for (var i = 0; i < widget.stops.length; i++) if (widget.stops[i].lat != null) (i, widget.stops[i])];
    await map.addCircles([
      for (final (_, s) in located)
        CircleOptions(
          geometry: LatLng(s.lat!, s.lng!),
          circleRadius: 13,
          circleColor: s.locationStatus == 'approximate' ? '#E65100' : '#1565C0',
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 2,
        ),
    ], [for (final (_, s) in located) {'id': s.id}]);
    await map.addSymbols([
      for (final (i, s) in located)
        SymbolOptions(geometry: LatLng(s.lat!, s.lng!), textField: '${i + 1}', textColor: '#FFFFFF', textSize: 12),
    ], [for (final (_, s) in located) {'id': s.id}]);
    if (fit && located.isNotEmpty) {
      final lats = located.map((e) => e.$2.lat!);
      final lngs = located.map((e) => e.$2.lng!);
      final sw = LatLng(lats.reduce((a, b) => a < b ? a : b), lngs.reduce((a, b) => a < b ? a : b));
      final ne = LatLng(lats.reduce((a, b) => a > b ? a : b), lngs.reduce((a, b) => a > b ? a : b));
      if (located.length == 1) {
        await map.moveCamera(CameraUpdate.newLatLngZoom(sw, 15));
      } else {
        await map.moveCamera(CameraUpdate.newLatLngBounds(LatLngBounds(southwest: sw, northeast: ne), left: 48, right: 48, top: 48, bottom: 120));
      }
    }
  }

  void _onTap(Map<String, dynamic>? data) {
    final id = data?['id'];
    final stop = widget.stops.where((s) => s.id == id).firstOrNull;
    if (stop != null) widget.onStopTap(stop);
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(mapConfigProvider).value ?? MapConfig.fallback;
    final country = ref.watch(sessionProvider)?.countryCode ?? 'NP';
    final c = AppConfig.countryCentre[country]!;
    return MapLibreMap(
      key: ValueKey(Theme.of(context).brightness),
      styleString: config.styleFor(Theme.of(context).brightness),
      initialCameraPosition: CameraPosition(target: LatLng(c.lat, c.lng), zoom: c.zoom),
      myLocationEnabled: true,
      compassEnabled: true,
      onMapCreated: (m) {
        _map = m;
        m.onCircleTapped.add((circle) => _onTap(circle.data));
        m.onSymbolTapped.add((symbol) => _onTap(symbol.data));
      },
      onStyleLoadedCallback: () {
        _styleReady = true;
        _draw(fit: true);
      },
    );
  }
}
