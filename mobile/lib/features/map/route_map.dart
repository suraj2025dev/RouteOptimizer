import 'dart:convert';
import 'dart:math' show Point;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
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
  const RouteMap({super.key, required this.route, required this.stops, required this.onStopTap, this.bottomInset = 0, this.onDrawingChanged});
  /// Null while there is no route yet: just the map.
  final RouteRow? route;
  final List<StopRow> stops;
  final void Function(StopRow stop) onStopTap;

  /// Height at the bottom that the stop list covers; the pins are fitted above it.
  final double bottomInset;

  /// Called when zone drawing starts and ends, so the stop list can make room.
  final void Function(bool drawing)? onDrawingChanged;

  @override
  ConsumerState<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends ConsumerState<RouteMap> {
  MapLibreMapController? _map;
  bool _styleReady = false;
  bool _drawing = false;
  final List<Offset> _path = [];
  /// Pin images already added to the current map style.
  final Set<String> _images = {};

  List<Map<String, dynamic>> get _zones => (jsonDecode(widget.route?.zones ?? '[]') as List).cast<Map<String, dynamic>>();

  @override
  void didUpdateWidget(covariant RouteMap old) {
    super.didUpdateWidget(old);
    if (!_styleReady || (listEquals(old.stops, widget.stops) && old.route?.zones == widget.route?.zones)) return;
    // Show new pins (stops were just added, or a location was set); otherwise leave the map where the driver put it.
    final before = {for (final s in old.stops) (s.id, s.lat, s.lng)};
    _draw(fit: widget.stops.any((s) => s.lat != null && !before.contains((s.id, s.lat, s.lng))));
  }

  bool _busy = false, _again = false, _fitNext = false;

  /// One drawing at a time: changes that arrive meanwhile (a scan session adds stops quickly) are drawn once at the
  /// end, or two overlapping drawings would leave double pins.
  Future<void> _draw({required bool fit}) async {
    _fitNext |= fit;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        final fitNow = _fitNext;
        _fitNext = false;
        await _drawOnce(fit: fitNow);
      } while (_again && mounted);
    } finally {
      _busy = false;
    }
  }

  void _setDrawing(bool on) {
    setState(() => _drawing = on);
    widget.onDrawingChanged?.call(on);
  }

  Future<void> _drawOnce({required bool fit}) async {
    final map = _map;
    if (map == null || !mounted) return;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    await map.clearFills();
    await map.clearSymbols();
    final zones = _zones..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));
    for (final z in zones) {
      final pts = (z['polygon'] as List).map((p) => LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble())).toList();
      await map.addFill(FillOptions(geometry: [[...pts, pts.first]], fillColor: z['color'] as String, fillOpacity: 0.18, fillOutlineColor: z['color'] as String), {'zone': z['id']});
    }
    final located = [for (var i = 0; i < widget.stops.length; i++) if (widget.stops[i].lat != null) (i, widget.stops[i])];
    // Numbered pins are drawn here as images, so they never depend on the map server's fonts.
    final pins = <SymbolOptions>[];
    for (final (i, s) in located) {
      final color = s.status != 'pending' ? const Color(0xFF9E9E9E) : s.locationStatus == 'approximate' ? const Color(0xFFE65100) : const Color(0xFF1565C0);
      final name = 'pin-${i + 1}-${color.toARGB32()}';
      if (_images.add(name)) await map.addImage(name, await numberedPin(i + 1, color, dpr));
      pins.add(SymbolOptions(geometry: LatLng(s.lat!, s.lng!), iconImage: name, zIndex: located.length - i));
    }
    await map.addSymbols(pins, [for (final (_, s) in located) {'id': s.id}]);
    if (fit && located.isNotEmpty) {
      final lats = located.map((e) => e.$2.lat!);
      final lngs = located.map((e) => e.$2.lng!);
      final sw = LatLng(lats.reduce((a, b) => a < b ? a : b), lngs.reduce((a, b) => a < b ? a : b));
      final ne = LatLng(lats.reduce((a, b) => a > b ? a : b), lngs.reduce((a, b) => a > b ? a : b));
      if (located.length == 1) {
        await map.moveCamera(CameraUpdate.newLatLngZoom(sw, 15));
        await map.moveCamera(CameraUpdate.scrollBy(0, widget.bottomInset / 2));
      } else {
        await map.moveCamera(CameraUpdate.newLatLngBounds(LatLngBounds(southwest: sw, northeast: ne), left: 48, right: 48, top: 72, bottom: 24 + widget.bottomInset));
      }
    }
  }

  /// With no pins to fit, starts where the driver is instead of showing the whole country.
  Future<void> _showDriver() async {
    if (widget.stops.any((s) => s.lat != null)) return;
    final pos = await ref.read(positionProvider.future);
    if (!mounted || widget.stops.any((s) => s.lat != null)) return;
    final country = AppConfig.countryCentre[ref.read(sessionProvider)?.countryCode ?? 'NP']!;
    if (pos.lat == country.lat && pos.lng == country.lng) return; // position unknown
    await _map?.moveCamera(CameraUpdate.newLatLngZoom(LatLng(pos.lat, pos.lng), 14));
    await _map?.moveCamera(CameraUpdate.scrollBy(0, widget.bottomInset / 2));
  }

  void _onTap(Map<String, dynamic>? data) {
    final id = data?['id'];
    final stop = widget.stops.where((s) => s.id == id).firstOrNull;
    if (stop != null) widget.onStopTap(stop);
  }

  Future<void> _finishLasso() async {
    final map = _map;
    final path = List.of(_path);
    _path.clear();
    _setDrawing(false);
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
    await ref.read(localStoreProvider).upsert(Entities.route, widget.route!.id, {'zones': [...zones, zone]});
    ref.read(syncEngineProvider).schedule();
    if (mounted) showSnack(context, '${zone['name']} added. Zones are driven in order when you optimise.');
  }

  Future<void> _manageZones() async {
    await showModalBottomSheet(context: context, builder: (_) => _ZonesSheet(route: widget.route!));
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
        // Top right, under the compass: the stop list covers the bottom, and the map credits must stay reachable.
        attributionButtonPosition: AttributionButtonPosition.topRight,
        attributionButtonMargins: const Point(12, 72),
        scrollGesturesEnabled: !_drawing,
        zoomGesturesEnabled: !_drawing,
        rotateGesturesEnabled: !_drawing,
        tiltGesturesEnabled: false,
        onMapCreated: (m) {
          _map = m;
          m.onSymbolTapped.add((symbol) => _onTap(symbol.data));
        },
        onStyleLoadedCallback: () {
          _styleReady = true;
          _images.clear();
          _draw(fit: true);
          _showDriver();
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
          if (widget.route != null) FilledButton.tonalIcon(
            onPressed: () => _setDrawing(!_drawing),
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
          right: 72,
          top: 64,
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

/// A round pin with a white border and the stop number, as PNG bytes at the screen's pixel density.
Future<Uint8List> numberedPin(int number, Color color, double dpr) async {
  final size = 30 * dpr;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final c = Offset(size / 2, size / 2);
  canvas.drawCircle(c, size / 2, Paint()..color = const Color(0xFFFFFFFF));
  canvas.drawCircle(c, size / 2 - 2 * dpr, Paint()..color = color);
  final text = TextPainter(
    text: TextSpan(text: '$number', style: TextStyle(color: const Color(0xFFFFFFFF), fontSize: (number < 100 ? 13 : 10) * dpr, fontWeight: FontWeight.bold)),
    textDirection: TextDirection.ltr,
  )..layout();
  text.paint(canvas, c - Offset(text.width / 2, text.height / 2));
  final image = await recorder.endRecording().toImage(size.ceil(), size.ceil());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}
