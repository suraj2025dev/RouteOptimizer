// The driving map keeps the zoom the driver chose while it follows the car. The map, GPS, server and voice are fakes;
// the fingers are real touches on the screen.
import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart' show OneSequenceGestureRecognizer;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:route_optimizer/core/api/api_client.dart';
import 'package:route_optimizer/core/auth/token_store.dart';
import 'package:route_optimizer/core/theme/app_theme.dart';
import 'package:route_optimizer/data/db/database.dart';
import 'package:route_optimizer/data/local_store.dart';
import 'package:route_optimizer/features/drive/navigation_screen.dart';
import 'package:route_optimizer/providers.dart';

/// Records where the app moves the map, and lets a test report what a gesture did to it.
class FakeMap extends MapLibrePlatform {
  final moves = <CameraPosition>[];
  CameraPosition at = const CameraPosition(target: LatLng(0, 0), zoom: 16.5);

  void gestureStarts() => onCameraMoveStartedPlatform(CameraMoveReason.gesture);
  void zoomedTo(double zoom) => onCameraMovePlatform(at = CameraPosition(target: at.target, zoom: zoom));
  void stops() => onCameraIdlePlatform(at);

  @override
  Future<void> initPlatform(int id) async {}
  @override
  Widget buildView(Map<String, dynamic> p, OnPlatformViewCreatedCallback created, Set<Factory<OneSequenceGestureRecognizer>>? g) => _View(created);
  @override
  Future<bool?> animateCamera(CameraUpdate u, {Duration? duration}) async {
    final to = CameraPosition.fromMap((u.toJson() as List)[1])!;
    moves.add(to);
    onCameraMoveStartedPlatform(CameraMoveReason.programmatic);
    onCameraMovePlatform(at = to);
    stops();
    return true;
  }

  @override
  Future<CameraPosition?> updateMapOptions(Map<String, dynamic> o) async => at;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _View extends StatefulWidget {
  const _View(this.created);
  final OnPlatformViewCreatedCallback created;
  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  @override
  void initState() {
    super.initState();
    widget.created(1);
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Color(0xFFDDE6DD), child: SizedBox.expand());
}

class FakeGps extends GeolocatorPlatform {
  final fixes = StreamController<Position>.broadcast();
  @override
  Future<LocationPermission> checkPermission() async => LocationPermission.whileInUse;
  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async => fix(-33.9);
  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) => fixes.stream;
}

Position fix(double lat, {double speed = 10}) => Position(
    latitude: lat, longitude: 151.2, timestamp: DateTime(2020), accuracy: 5, altitude: 0, altitudeAccuracy: 0, heading: 0, headingAccuracy: 0, speed: speed, speedAccuracy: 0);

class FakeApi implements ApiClient {
  @override
  Future<dynamic> post(String path, {Object? body, bool auth = true}) async => <String, dynamic>{
        'shape': [[-33.9, 151.2], [-33.8, 151.2]],
        'distanceMeters': 11000,
        'durationSeconds': 900,
        'maneuvers': [
          {'type': 1, 'instruction': 'Drive north', 'lengthMeters': 11000, 'beginShapeIndex': 0, 'endShapeIndex': 1},
          {'type': 4, 'instruction': 'You have arrived', 'lengthMeters': 0, 'beginShapeIndex': 1, 'endShapeIndex': 1},
        ],
      };
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class SignedIn extends TokenStore {
  SignedIn() {
    profile = const Profile(id: 'me', email: '', displayName: 'Driver', countryCode: 'AU', themeMode: 'light', emailConfirmed: true);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FakeMap map;
  late FakeGps gps;
  late double lat;

  setUpAll(() async {
    final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    Future<ByteData> file(String name) async => ByteData.sublistView(await File('$fonts/$name').readAsBytes());
    await (FontLoader('Roboto')..addFont(file('Roboto-Regular.ttf'))..addFont(file('Roboto-Medium.ttf'))..addFont(file('Roboto-Bold.ttf'))).load();
    await (FontLoader('MaterialIcons')..addFont(file('MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    map = FakeMap();
    gps = FakeGps();
    lat = -33.9;
    final real = MapLibrePlatform.createInstance;
    MapLibrePlatform.createInstance = () => map;
    addTearDown(() => MapLibrePlatform.createInstance = real);
    GeolocatorPlatform.instance = gps;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => 1)
      ..setMockMethodCallHandler(const MethodChannel('github.com/aaassseee/screen_brightness'), (_) async => null)
      ..setMockMessageHandler('dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
          (_) async => const StandardMessageCodec().encodeMessage([null]));
  });
  tearDown(() => db.close());

  Future<void> show(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    final stop = (await t.runAsync(() async {
      final store = LocalStore(db);
      await store.upsert(Entities.route, 'r', {'name': 'Run', 'routeDate': '2020-01-06'});
      await store.upsert(Entities.stop, 's', {'routeId': 'r', 'address': {'line1': '12 King Street', 'locality': 'Newtown', 'countryCode': 'AU'}, 'lat': -33.8, 'lng': 151.2});
      return db.select(db.stops).getSingle();
    }))!;
    await t.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(SignedIn()),
        apiProvider.overrideWithValue(FakeApi()),
      ],
      child: RepaintBoundary(key: const ValueKey('shot'), child: MaterialApp(theme: AppTheme.light(), debugShowCheckedModeBanner: false, home: NavigationScreen(stop: stop))),
    ));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 300));
  }

  /// The car moves on. The camera follows at most every 900 ms of real time.
  Future<void> drive(WidgetTester t, {double speed = 10}) async {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 950)));
    gps.fixes.add(fix(lat += 0.0005, speed: speed));
    await t.pump();
    await t.pump();
  }

  Future<void> pinchTo(WidgetTester t, double zoom, {bool driveDuring = false}) async {
    final a = await t.startGesture(const Offset(180, 380), pointer: 1);
    final b = await t.startGesture(const Offset(230, 380), pointer: 2);
    map.gestureStarts();
    await a.moveBy(const Offset(-60, 0));
    await b.moveBy(const Offset(60, 0));
    map.zoomedTo(zoom);
    if (driveDuring) await drive(t);
    await a.up();
    await b.up();
    map.stops();
    await t.pump(const Duration(milliseconds: 500));
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('directions that arrive before the map has loaded still start navigation', (t) async {
    await show(t); // the fake map never reports its style as loaded
    expect(find.text('You have arrived'), findsOneWidget);
    await drive(t);
    expect(map.moves, hasLength(1));
    await close(t);
  });

  testWidgets('a pinched zoom holds while the map keeps following, until re-centred', (t) async {
    await show(t);
    await drive(t);
    expect(map.moves.last.zoom, 16.5);
    expect(find.text('Re-centre'), findsNothing);

    final before = map.moves.length;
    await pinchTo(t, 13, driveDuring: true);
    expect(map.moves.length, before, reason: 'the map must not fight the fingers');

    await drive(t);
    expect(map.moves.last.zoom, 13);
    expect(map.moves.last.target.latitude, closeTo(lat, 1e-6));
    await drive(t, speed: 25);
    expect(map.moves.last.zoom, 13, reason: 'nor change when the car speeds up');

    final dir = Platform.environment['SHOTS'];
    if (dir != null) {
      await t.runAsync(() async {
        final b = t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
        final png = await (await b.toImage(pixelRatio: 2)).toByteData(format: ImageByteFormat.png);
        File('$dir/navigation.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    await t.tap(find.text('Re-centre'));
    await t.pump();
    expect(map.moves.last.zoom, 15.5);
    expect(find.text('Re-centre'), findsNothing);
    await close(t);
  });

  testWidgets('dragging looks around until re-centred; a tap changes nothing', (t) async {
    await show(t);
    await drive(t);
    await t.tapAt(const Offset(200, 380));
    await t.pump(const Duration(milliseconds: 500));
    var before = map.moves.length;
    await drive(t);
    expect(map.moves.length, before + 1);

    final g = await t.startGesture(const Offset(200, 380));
    map.gestureStarts();
    await g.moveBy(const Offset(0, 90));
    await g.up();
    before = map.moves.length;
    // Still gliding when the finger is long gone.
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Re-centre'), findsNothing);
    map.stops();
    await t.pump();
    await drive(t);
    expect(map.moves.length, before);

    await t.tap(find.text('Re-centre'));
    await t.pump();
    expect(map.moves.last.target.latitude, closeTo(lat, 1e-6));
    before = map.moves.length;
    await drive(t);
    expect(map.moves.length, before + 1);
    await close(t);
  });

  testWidgets('double tap zooms in and stays', (t) async {
    await show(t);
    await drive(t);
    await t.tapAt(const Offset(200, 380));
    await t.pump(const Duration(milliseconds: 100));
    await t.tapAt(const Offset(200, 380));
    map.gestureStarts();
    map.zoomedTo(17.5);
    map.stops();
    await t.pump(const Duration(milliseconds: 500));
    await drive(t);
    expect(map.moves.last.zoom, 17.5);
    await close(t);
  });
}
