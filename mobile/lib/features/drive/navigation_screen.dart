import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/address/address_formatter.dart';
import '../../core/api/api_client.dart';
import '../../data/db/database.dart';
import '../../data/queries.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../map/map_config.dart';
import 'follow_camera.dart';
import 'handoff.dart';
import 'nav_logic.dart';
import '../../core/location.dart';

/// Turn-by-turn driving to one stop. Directions come from the server (Valhalla on OpenStreetMap); following the line,
/// spoken prompts and re-routing happen on the phone. Pops with true when the driver arrives.
class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({super.key, required this.stop});
  final StopRow stop;

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  final _tts = FlutterTts();
  MapLibreMapController? _map;
  bool _styleReady = false;
  Line? _line;
  StreamSubscription<Position>? _gps;
  Directions? _dir;
  NavState? _state;
  String? _error;
  bool _loading = true;
  bool _rerouting = false;
  int _offCount = 0;
  Maneuver? _spokenFor;
  final _said = <int>{};
  bool _dimmed = false;
  DateTime _lastCamera = DateTime(2000);
  final _camera = FollowCamera();
  Timer? _settle;
  Position? _lastFix;

  DrivePrefs get _prefs => ref.read(drivePrefsProvider).value ?? const DrivePrefs();

  @override
  void initState() {
    super.initState();
    unawaited(WakelockPlus.enable());
    unawaited(_tts.setLanguage('en-US'));
    unawaited(_start());
  }

  @override
  void dispose() {
    _gps?.cancel();
    _settle?.cancel();
    unawaited(_tts.stop());
    unawaited(WakelockPlus.disable());
    unawaited(ScreenBrightness.instance.resetApplicationScreenBrightness().catchError((_) {}));
    super.dispose();
  }

  Future<void> _start() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        setState(() {
          _error = 'Allow location to navigate in the app, or use Google Maps or Waze below.';
          _loading = false;
        });
        return;
      }
      final here = await Locator.current(timeLimit: const Duration(seconds: 15));
      await _route(here);
      // Battery saver: fewer, coarser fixes. Normal: every 5 m.
      final saver = _prefs.batterySaver;
      _gps = Locator.stream(
        accuracy: saver ? LocationAccuracy.medium : LocationAccuracy.bestForNavigation,
        distanceFilter: saver ? 20 : 5,
        interval: Duration(seconds: saver ? 4 : 1),
      ).listen(_onFix, onError: (_) {});
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is TimeoutException ? 'No GPS fix yet. Step outside or use Google Maps or Waze below.' : errorText(e);
          _loading = false;
        });
      }
    }
  }

  Future<void> _route(Position from) async {
    final country = ref.read(sessionProvider)?.countryCode ?? 'NP';
    try {
      final j = await ref.read(apiProvider).post('/v1/directions', body: {
        'countryCode': country,
        'from': {'lat': from.latitude, 'lng': from.longitude},
        'to': {'lat': widget.stop.lat, 'lng': widget.stop.lng},
        if (from.speed > 2 && from.heading >= 0) 'heading': from.heading,
      }) as Map<String, dynamic>;
      _dir = Directions.fromJson(j);
      _said.clear();
      _spokenFor = null;
      _offCount = 0;
      _state = NavMath.locate(_dir!, from.latitude, from.longitude);
      _error = null;
      await _drawLine();
      _announce(from.speed, force: true);
    } on ApiException catch (e) {
      _error = e.code == 'directions_unavailable' ? '${e.message} Use Google Maps or Waze below.' : e.message;
    } on OfflineException {
      _error = 'No signal for directions. Use Google Maps or Waze below; they can work with offline maps.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _drawLine() async {
    final map = _map, d = _dir;
    if (map == null || d == null || !_styleReady) return; // drawn once the map has loaded
    if (_line != null) await map.removeLine(_line!);
    _line = await map.addLine(LineOptions(
      geometry: [for (final p in d.shape) LatLng(p.$1, p.$2)],
      lineColor: '#1E88E5',
      lineWidth: 7,
      lineOpacity: 0.85,
    ));
  }

  void _onFix(Position p) {
    _lastFix = p;
    final d = _dir;
    if (d == null || !mounted) return;
    final s = NavMath.locate(d, p.latitude, p.longitude, fromSegment: _state?.segment ?? 0);
    setState(() => _state = s);
    if (s.arrived) {
      unawaited(_speak('You have arrived.'));
      _gps?.cancel();
      return;
    }
    // Re-route after three fixes more than 50 m off the line.
    if (s.offRouteMeters > 50) {
      if (++_offCount >= 3 && !_rerouting) {
        _rerouting = true;
        unawaited(_speak('Re-routing.'));
        unawaited(_route(p).whenComplete(() => _rerouting = false));
      }
    } else {
      _offCount = 0;
    }
    _announce(p.speed);
    _follow(p);
    unawaited(_battery(s));
  }

  void _announce(double speed, {bool force = false}) {
    final s = _state;
    final m = s?.next;
    if (s == null || m == null) return;
    if (!identical(m, _spokenFor)) {
      _spokenFor = m;
      _said.clear();
    }
    final say = m.verbalPre ?? m.instruction;
    if (force) {
      unawaited(_speak(s.toNextMeters > 80 ? 'In ${NavMath.distanceText(s.toNextMeters)}, $say' : say));
      return;
    }
    final t = NavMath.announceThreshold(s.toNextMeters, speed, _said);
    if (t == null) return;
    _said.add(t);
    unawaited(_speak(t == 60 ? say : 'In ${NavMath.distanceText(s.toNextMeters)}, $say'));
  }

  Future<void> _speak(String text) async {
    if (_prefs.voice) await _tts.speak(text);
  }

  void _follow(Position p) {
    final map = _map;
    if (map == null || !_camera.canFollow) return;
    // Battery saver moves the camera at most every 5 s.
    final gap = _prefs.batterySaver ? const Duration(seconds: 5) : const Duration(milliseconds: 900);
    if (DateTime.now().difference(_lastCamera) < gap) return;
    _lastCamera = DateTime.now();
    unawaited(map.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
      target: LatLng(p.latitude, p.longitude),
      zoom: _camera.zoomFor(p.speed),
      bearing: p.heading >= 0 ? p.heading : 0,
      tilt: 45,
    ))));
  }

  void _touchDown(PointerDownEvent e) {
    _settle?.cancel();
    _camera.down(e.pointer, e.localPosition, _map?.cameraPosition?.zoom);
  }

  void _touchUp(PointerEvent e) {
    _camera.up(e.pointer);
    if (_camera.touching) return;
    // Leaves time for a second tap, and for the glide after a flick to start.
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 400), _settled);
  }

  /// Called after the fingers are off, and again when a glide ends.
  void _settled() {
    final map = _map;
    if (!mounted || map == null || !_camera.handled || _camera.touching || (_settle?.isActive ?? false) || map.isCameraMoving) return;
    setState(() => _camera.settled(map.cameraPosition?.zoom));
  }

  void _recentre() {
    setState(_camera.recentre);
    _lastCamera = DateTime(2000);
    final p = _lastFix;
    if (p != null) _follow(p);
  }

  /// Battery saver dims the screen while the next turn is more than 800 m away and brightens it near turns.
  Future<void> _battery(NavState s) async {
    if (!_prefs.batterySaver) return;
    final dim = s.toNextMeters > 800;
    if (dim == _dimmed) return;
    _dimmed = dim;
    try {
      dim ? await ScreenBrightness.instance.setApplicationScreenBrightness(0.15) : await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
  }

  Future<void> _handoff(NavApp app) async {
    final ok = await Handoff.open(app, widget.stop.lat!, widget.stop.lng!);
    if (!ok && mounted) showSnack(context, 'Could not open ${app.label}.');
  }

  IconData _icon(Maneuver? m) {
    if (m == null) return Icons.flag;
    return switch (m.type) {
      9 || 10 => Icons.turn_right,
      14 || 15 => Icons.turn_left,
      11 || 12 => Icons.u_turn_right,
      13 => Icons.u_turn_left,
      16 || 17 => Icons.turn_slight_right,
      18 || 19 => Icons.turn_slight_left,
      20 || 21 => Icons.fork_right,
      22 || 23 => Icons.fork_left,
      26 || 27 => Icons.roundabout_right,
      4 || 5 || 6 => Icons.flag,
      _ => Icons.straight,
    };
  }

  String _clock(double secondsFromNow) {
    final t = DateTime.now().add(Duration(seconds: secondsFromNow.round()));
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(mapConfigProvider).value ?? MapConfig.fallback;
    final s = _state;
    final scheme = Theme.of(context).colorScheme;
    final stop = widget.stop;
    return Scaffold(
      body: Stack(children: [
        Listener(
          onPointerDown: _touchDown,
          onPointerMove: (e) => _camera.move(e.pointer, e.localPosition),
          onPointerUp: _touchUp,
          onPointerCancel: _touchUp,
          child: MapLibreMap(
            styleString: config.styleFor(Theme.of(context).brightness),
            initialCameraPosition: CameraPosition(target: LatLng(stop.lat!, stop.lng!), zoom: 15),
            myLocationEnabled: true,
            myLocationRenderMode: MyLocationRenderMode.gps,
            compassEnabled: false,
            trackCameraPosition: true,
            onCameraIdle: _settled,
            onMapCreated: (c) => _map = c,
            onStyleLoadedCallback: () {
              _styleReady = true;
              unawaited(_drawLine());
            },
          ),
        ),
        SafeArea(
          child: Column(children: [
            Card(
              color: scheme.primary,
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Icon(_icon(s?.next), color: scheme.onPrimary, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _loading
                        ? Text('Finding the way…', style: TextStyle(color: scheme.onPrimary, fontSize: 18))
                        : _error != null
                            ? Text(_error!, style: TextStyle(color: scheme.onPrimary))
                            : s == null || s.arrived
                                ? Text('Arrived', style: TextStyle(color: scheme.onPrimary, fontSize: 22, fontWeight: FontWeight.bold))
                                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(NavMath.distanceText(s.toNextMeters), style: TextStyle(color: scheme.onPrimary, fontSize: 26, fontWeight: FontWeight.bold)),
                                    Text(s.next?.instruction ?? '', style: TextStyle(color: scheme.onPrimary, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ]),
                  ),
                  IconButton(
                    tooltip: 'Spoken directions',
                    color: scheme.onPrimary,
                    icon: Icon(_prefs.voice ? Icons.volume_up : Icons.volume_off),
                    onPressed: () async {
                      await ref.read(drivePrefsProvider.notifier).set(voice: !_prefs.voice);
                      if (!_prefs.voice) await _tts.stop();
                      setState(() {});
                    },
                  ),
                ]),
              ),
            ),
            if (_rerouting) const Chip(avatar: Icon(Icons.alt_route, size: 18), label: Text('Re-routing…')),
            const Spacer(),
            if (_camera.changed)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: FilledButton.icon(onPressed: _recentre, icon: const Icon(Icons.my_location), label: const Text('Re-centre')),
                ),
              ),
            Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(AddressFormatter.singleLine(stop.addr), style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (s != null && !s.arrived)
                    Text('${NavMath.distanceText(s.remainingMeters)} · ${math.max(1, (s.remainingSeconds / 60).round())} min · arrive ${_clock(s.remainingSeconds)}'),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    for (final app in [NavApp.googleMaps, NavApp.waze, NavApp.here])
                      OutlinedButton(onPressed: () => _handoff(app), child: Text(app.label)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Close'))),
                    const SizedBox(width: 8),
                    Expanded(child: FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text("I'm here"))),
                  ]),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
