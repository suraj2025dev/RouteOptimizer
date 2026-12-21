import 'dart:convert';
import 'dart:math' show Point;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../core/ids.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import 'map_config.dart';

const zoneColors = ['#8E24AA', '#00897B', '#F4511E', '#3949AB', '#C0CA33', '#6D4C41', '#D81B60', '#039BE5'];

/// The route's stops on the map, numbered in route order, with its lasso zones. "Draw zone" lets the driver circle a
/// cluster of pins with a finger; zones are driven in their order when optimising.
class RouteMap extends ConsumerStatefulWidget {
  const RouteMap({super.key, required this.route, required this.stops, required this.onStopTap});
  final RouteRow route;
  final List<StopRow> stops;
  final void Function(StopRow stop) onStopTap;

  @override
  ConsumerState<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends ConsumerState<RouteMap> {
  MapLibreMapController? _map;
  bool _styleReady = false;
  bool _drawing = false;
  final List<Offset> _path = [];

  List<Map<String, dynamic>> get _zones => (jsonDecode(widget.route.zones) as List).cast<Map<String, dynamic>>();

  @override
  void didUpdateWidget(covariant RouteMap old) {
    super.didUpdateWidget(old);
    if (_styleReady) _draw(fit: false);
  }

  Future<void> _draw({required bool fit}) async {
    final map = _map;
    if (map == null) return;
    await map.clearFills();
    await map.clearCircles();
    await map.clearSymbols();
    final zones = _zones..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
    for (final z in zones) {
      final pts = (z['polygon'] as List).map((p) => LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble())).toList();
      await map.addFill(FillOptions(geometry: [[...pts, pts.first]], fillColor: z['color'] as String, fillOpacity: 0.18, fillOutlineColor: z['color'] as String), {'zone': z['id']});
    }
    final located = [for (var i = 0; i < widget.stops.length; i++) if (widget.stops[i].lat != null) (i, widget.stops[i])];
    await map.addCircles([
      for (final (_, s) in located)
        CircleOptions(
          geometry: LatLng(s.lat!, s.lng!),
          circleRadius: 13,
          circleColor: s.status != 'pending' ? '#9E9E9E' : s.locationStatus == 'approximate' ? '#E65100' : '#1565C0',
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 2,
        ),
    ], [for (final (_, s) in located) {'id': s.id}]);
    await map.addSymbols([
      for (final (i, s) in located) SymbolOptions(geometry: LatLng(s.lat!, s.lng!), textField: '${i + 1}', textColor: '#FFFFFF', textSize: 12),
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

  Future<void> _finishLasso() async {
    final map = _map;
    final path = List.of(_path);
    setState(() {
      _drawing = false;
      _path.clear();
    });
    if (map == null || path.length < 8) {
      showSnack(context, 'Draw a loop around the stops.');
      return;
    }
    // Keep about one point every 12 px, at most 200 points.
    final simple = <Offset>[path.first];
    for (final p in path.skip(1)) {
      if ((p - simple.last).distance >= 12) simple.add(p);
    }
    final step = (simple.length / 200).ceil();
    final pts = [for (var i = 0; i < simple.length; i += step) simple[i]];
    final polygon = <List<double>>[];
    for (final p in pts) {
      final ll = await map.toLatLng(Point(p.dx, p.dy));
      polygon.add([double.parse(ll.latitude.toStringAsFixed(6)), double.parse(ll.longitude.toStringAsFixed(6))]);
    }
    if (polygon.length < 3) return;
    final zones = _zones;
    final order = zones.isEmpty ? 0 : zones.map((z) => z['order'] as int).reduce((a, b) => a > b ? a : b) + 1;
    final zone = {'id': newId(), 'name': 'Zone ${zones.length + 1}', 'color': zoneColors[zones.length % zoneColors.length], 'order': order, 'polygon': polygon};
    await ref.read(localStoreProvider).upsert(Entities.route, widget.route.id, {'zones': [...zones, zone]});
    ref.read(syncEngineProvider).schedule();
    if (mounted) showSnack(context, '${zone['name']} added. Zones are driven in order when you optimise.');
  }

  Future<void> _manageZones() async {
    await showModalBottomSheet(context: context, builder: (_) => _ZonesSheet(route: widget.route));
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(mapConfigProvider).value ?? MapConfig.fallback;
    final country = ref.watch(sessionProvider)?.countryCode ?? 'NP';
    final c = AppConfig.countryCentre[country]!;
    return Stack(children: [
      MapLibreMap(
        key: ValueKey(Theme.of(context).brightness),
        styleString: config.styleFor(Theme.of(context).brightness),
        initialCameraPosition: CameraPosition(target: LatLng(c.lat, c.lng), zoom: c.zoom),
        myLocationEnabled: true,
        compassEnabled: true,
        scrollGesturesEnabled: !_drawing,
        zoomGesturesEnabled: !_drawing,
        rotateGesturesEnabled: !_drawing,
        tiltGesturesEnabled: false,
        onMapCreated: (m) {
          _map = m;
          m.onCircleTapped.add((circle) => _onTap(circle.data));
          m.onSymbolTapped.add((symbol) => _onTap(symbol.data));
        },
        onStyleLoadedCallback: () {
          _styleReady = true;
          _draw(fit: true);
        },
      ),
      if (_drawing)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => setState(() => _path..clear()..add(d.localPosition)),
            onPanUpdate: (d) => setState(() => _path.add(d.localPosition)),
            onPanEnd: (_) => _finishLasso(),
            child: CustomPaint(painter: _LassoPainter(_path, Theme.of(context).colorScheme.primary)),
          ),
        ),
      Positioned(
        left: 12,
        top: 12,
        child: Wrap(spacing: 8, children: [
          FilledButton.tonalIcon(
            onPressed: () => setState(() => _drawing = !_drawing),
            icon: Icon(_drawing ? Icons.close : Icons.gesture),
            label: Text(_drawing ? 'Cancel' : 'Draw zone'),
          ),
          if (_zones.isNotEmpty && !_drawing)
            FilledButton.tonalIcon(onPressed: _manageZones, icon: const Icon(Icons.layers_outlined), label: Text('Zones (${_zones.length})')),
        ]),
      ),
      if (_drawing)
        const Positioned(
          left: 12,
          right: 12,
          bottom: 100,
          child: Card(child: Padding(padding: EdgeInsets.all(12), child: Text('Draw a loop around a group of pins with one finger.'))),
        ),
    ]);
  }
}

class _LassoPainter extends CustomPainter {
  _LassoPainter(this.path, this.color);
  final List<Offset> path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (path.length < 2) return;
    final p = Path()..moveTo(path.first.dx, path.first.dy);
    for (final o in path.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(p, Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_LassoPainter old) => true;
}

/// Reorder, rename or delete zones.
class _ZonesSheet extends ConsumerStatefulWidget {
  const _ZonesSheet({required this.route});
  final RouteRow route;
  @override
  ConsumerState<_ZonesSheet> createState() => _ZonesSheetState();
}

class _ZonesSheetState extends ConsumerState<_ZonesSheet> {
  late List<Map<String, dynamic>> _zones = (jsonDecode(widget.route.zones) as List).cast<Map<String, dynamic>>()
    ..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

  Future<void> _save() async {
    final ordered = [for (var i = 0; i < _zones.length; i++) {..._zones[i], 'order': i}];
    await ref.read(localStoreProvider).upsert(Entities.route, widget.route.id, {'zones': ordered});
    ref.read(syncEngineProvider).schedule();
  }

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        const ListTile(title: Text('Zones'), subtitle: Text('Driven top to bottom. Drag to change the order.')),
        Flexible(
          child: ReorderableListView(
            shrinkWrap: true,
            onReorderItem: (from, to) {
              setState(() {
                final z = _zones.removeAt(from);
                _zones.insert(to, z);
              });
              _save();
            },
            children: [
              for (final z in _zones)
                ListTile(
                  key: ValueKey(z['id']),
                  leading: CircleAvatar(backgroundColor: Color(int.parse('FF${(z['color'] as String).substring(1)}', radix: 16)), radius: 10),
                  title: Text(z['name'] as String),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      setState(() => _zones = [..._zones]..remove(z));
                      _save();
                    },
                  ),
                  onTap: () async {
                    final c = TextEditingController(text: z['name'] as String);
                    final name = await showDialog<String>(
                      context: context,
                      builder: (d) => AlertDialog(
                        title: const Text('Zone name'),
                        content: TextField(controller: c, autofocus: true, maxLength: 40),
                        actions: [FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('Save'))],
                      ),
                    );
                    if (name == null || name.isEmpty) return;
                    setState(() => _zones = [for (final x in _zones) x['id'] == z['id'] ? {...x, 'name': name} : x]);
                    _save();
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ]);
}
