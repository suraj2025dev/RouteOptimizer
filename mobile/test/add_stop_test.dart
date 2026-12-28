// Adding stops by scanning a label or typing, and the stop list over the map. The camera, the label reader and the
// address search are fakes; the database is real (in memory).
import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:route_optimizer/core/address/address.dart';
import 'package:route_optimizer/core/auth/token_store.dart';
import 'package:route_optimizer/core/theme/app_theme.dart';
import 'package:route_optimizer/data/db/database.dart';
import 'package:route_optimizer/data/local_store.dart';
import 'package:route_optimizer/data/queries.dart';
import 'package:route_optimizer/features/routes/current_route.dart';
import 'package:route_optimizer/features/routes/route_screen.dart';
import 'package:route_optimizer/features/stops/add_stop_screen.dart';
import 'package:route_optimizer/features/stops/geocode.dart';
import 'package:route_optimizer/features/stops/label_reader.dart';
import 'package:route_optimizer/providers.dart';
import 'package:route_optimizer/sync/sync_engine.dart';

class FakeCamera extends CameraPlatform {
  bool denied = false;
  int open = 0;

  @override
  Future<List<CameraDescription>> availableCameras() async =>
      const [CameraDescription(name: '0', lensDirection: CameraLensDirection.back, sensorOrientation: 90)];
  @override
  Future<int> createCameraWithSettings(CameraDescription d, MediaSettings s) async {
    if (denied) throw PlatformException(code: 'CameraAccessDenied');
    open++;
    return 1;
  }

  @override
  Future<void> initializeCamera(int id, {ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown}) async {}
  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int id) =>
      Stream.value(CameraInitializedEvent(id, 1920, 1080, ExposureMode.auto, true, FocusMode.auto, true));
  @override
  Stream<CameraErrorEvent> onCameraError(int id) => Stream.fromFuture(Completer<CameraErrorEvent>().future);
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() => const Stream.empty();
  @override
  Future<XFile> takePicture(int id) async => XFile('/nonexistent/label.jpg');
  @override
  Widget buildPreview(int id) => const ColoredBox(color: Colors.blueGrey);
  @override
  Future<void> dispose(int id) async => open--;
}

class FakeReader extends LabelReader {
  List<String> lines = [];
  @override
  Future<List<String>> read(String path) async => lines;
}

class FakeGeocoder implements Geocoder {
  final asked = <String>[];
  Map<String, GeocodeResult> known = {};
  @override
  Future<List<GeocodeResult>> search(String text) async {
    asked.add(text);
    return [?known[text]];
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Never talks to a server.
class NoSync implements SyncEngine {
  @override
  void schedule([Duration delay = Duration.zero]) {}
  @override
  SyncStatus get current => const SyncStatus(SyncPhase.idle);
  @override
  Stream<SyncStatus> get status => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class SignedIn extends TokenStore {
  SignedIn() {
    profile = const Profile(id: 'me', email: '', displayName: 'Driver', countryCode: 'AU', themeMode: 'light', emailConfirmed: true);
  }
}

class Online extends ConnectionNotifier {
  @override
  bool build() => true;
}

GeocodeResult place(String line1, {String status = 'exact'}) => GeocodeResult(
      label: line1,
      lines: [line1, 'NEWTOWN NSW 2042'],
      address: Address(line1: line1, locality: 'Newtown', region: 'NSW', postcode: '2042', countryCode: 'AU'),
      lat: -33.897,
      lng: 151.179,
      locationStatus: status,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FakeCamera camera;
  late FakeReader reader;
  late FakeGeocoder geocoder;

  setUpAll(() async {
    // Real letter widths: the default test font is much wider and overflows buttons that fit on a phone.
    final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    Future<ByteData> file(String name) async => ByteData.sublistView(await File('$fonts/$name').readAsBytes());
    await (FontLoader('Roboto')..addFont(file('Roboto-Regular.ttf'))..addFont(file('Roboto-Medium.ttf'))..addFont(file('Roboto-Bold.ttf'))).load();
    await (FontLoader('MaterialIcons')..addFont(file('MaterialIcons-Regular.otf'))).load();
  });

  setUp(() async {
    // The map itself is Android's; here it never opens.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform_views, (c) async => c.method == 'create' ? await Completer<int>().future : null);
    db = AppDatabase(NativeDatabase.memory());
    camera = FakeCamera();
    CameraPlatform.instance = camera;
    reader = FakeReader();
    geocoder = FakeGeocoder();
    final store = LocalStore(db);
    await store.upsert(Entities.route, 'r', {'name': 'Monday run', 'routeDate': '2020-01-06'});
    // The built-in types come from the server.
    final now = DateTime.now();
    await store.applyFields(Entities.stopType, 'd', {'name': 'Delivery', 'kind': 'delivery', 'builtIn': true, 'color': '#1E88E5', 'sortOrder': 0}, now, version: 1);
    await store.applyFields(Entities.stopType, 'p', {'name': 'Pickup', 'kind': 'pickup', 'builtIn': true, 'color': '#F4511E', 'sortOrder': 1}, now, version: 1);
  });
  tearDown(() => db.close());

  Future<void> show(WidgetTester t, Widget screen) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(SignedIn()),
        syncEngineProvider.overrideWithValue(NoSync()),
        connectionProvider.overrideWith(Online.new),
        positionProvider.overrideWith((ref) async => (lat: -33.87, lng: 151.2)),
        labelReaderProvider.overrideWithValue(reader),
        geocoderProvider.overrideWithValue(geocoder),
      ],
      child: RepaintBoundary(key: const ValueKey('shot'), child: MaterialApp(theme: AppTheme.light(), debugShowCheckedModeBanner: false, home: screen)),
    ));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  /// Takes the screen down inside the test, so the database's stream timers finish before the test ends.
  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> shot(WidgetTester t, String name) async {
    final dir = Platform.environment['SHOTS'];
    if (dir == null) return;
    await t.runAsync(() async {
      final b = t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
      final png = await (await b.toImage(pixelRatio: 2)).toByteData(format: ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  testWidgets('scan, add, switch to pickup, and the camera is back for the next label', (t) async {
    reader.lines = ['TO:', 'Jane Citizen', '12 King Street', 'Newtown NSW 2042', 'Leave at the side door', 'Ph: 0412 345 678'];
    // The full text finds nothing because of the last line; without it the address matches.
    geocoder.known['12 King Street, Newtown NSW 2042'] = place('12 King Street');
    await show(t, const AddStopScreen(routeId: 'r'));
    expect(find.text('Scan label'), findsOneWidget);
    await shot(t, '2-scan');

    await t.tap(find.text('Scan label'));
    await settle(t);
    expect(geocoder.asked, ['12 King Street, Newtown NSW 2042, Leave at the side door', '12 King Street, Newtown NSW 2042']);
    expect(camera.open, 0, reason: 'the camera is released while the results show');
    await shot(t, '3-match');

    await t.tap(find.byKey(const ValueKey('search-result-0')));
    await settle(t);
    var stop = (await db.select(db.stops).get()).single;
    expect(stop.stopTypeId, 'd');
    expect(stop.locationStatus, 'exact');
    expect(stop.recipientName, 'Jane Citizen');
    expect(stop.phone, '0412345678');
    expect(find.text('Scan label'), findsOneWidget);
    expect(camera.open, 1);
    await shot(t, '4-added');

    await t.tap(find.text('Pickup'));
    await settle(t);
    stop = (await db.select(db.stops).get()).single;
    expect(stop.stopTypeId, 'p');

    await t.tap(find.text('Undo'));
    await settle(t);
    expect(await db.select(db.stops).get(), isEmpty);
    expect(find.text('Add stops'), findsOneWidget);
    await close(t);
    expect(camera.open, 0);
  });

  testWidgets('typing: no camera, no pin; an address nobody knows can still be added', (t) async {
    await show(t, const AddStopScreen(routeId: 'r', typing: true));
    expect(camera.open, 0);
    expect(find.textContaining('pin'), findsNothing);
    await t.enterText(find.byType(TextField), 'Blue gate behind the temple');
    await settle(t);
    await t.tap(find.text('Add “Blue gate behind the temple” as typed'));
    await settle(t);
    final stop = (await db.select(db.stops).get()).single;
    expect(stop.locationStatus, 'missing');
    expect(stop.stopTypeId, 'd');
    expect(find.text('Pickup'), findsOneWidget);
    expect(camera.open, 0, reason: 'a typed stop leaves the keyboard ready for the next one');
    await close(t);
  });

  testWidgets('without camera permission the driver can still type', (t) async {
    camera.denied = true;
    await show(t, const AddStopScreen(routeId: 'r'));
    expect(find.text('Open phone settings'), findsOneWidget);
    geocoder.known['1 Hill St'] = place('1 Hill St', status: 'approximate');
    await t.enterText(find.byType(TextField), '1 Hill St');
    await settle(t);
    await t.tap(find.byKey(const ValueKey('search-result-0')));
    await settle(t);
    expect((await db.select(db.stops).get()).single.locationStatus, 'approximate');
    expect(find.textContaining('Only the street or area matched'), findsOneWidget);
    await close(t);
  });

  testWidgets('the app opens on the map, with the stops in a sheet over it', (t) async {
    final store = LocalStore(db);
    for (final (i, a) in ['12 King Street', '48 Enmore Road', '7 Australia Street', '101 Wilson Street', '3 Lennox Street', '22 Church Street'].indexed) {
      await store.upsert(Entities.stop, 's$i', {
        'routeId': 'r', 'sequence': i, 'stopTypeId': i == 1 ? 'p' : 'd', 'lat': -33.89 - i / 500, 'lng': 151.17 + i / 500, 'locationStatus': i == 2 ? 'approximate' : 'exact',
        'address': {'line1': a, 'locality': 'Newtown', 'region': 'NSW', 'postcode': '2042', 'countryCode': 'AU'},
      });
    }
    await show(t, const RouteScreen());
    await settle(t);
    final screen = t.getSize(find.byType(RouteScreen)).height;
    double top() => t.getTopLeft(find.text('Scan label')).dy;
    expect(find.text('12 King Street'), findsOneWidget);
    expect(top(), inInclusiveRange(screen * 0.5, screen * 0.7));
    expect(find.text('Not optimised'), findsOneWidget);
    expect(find.byIcon(Icons.drag_handle), findsNothing, reason: 'only the optimiser orders stops');
    await shot(t, '1-map');

    await t.fling(find.text('12 King Street'), const Offset(0, -500), 2000);
    await settle(t);
    expect(top(), lessThan(screen * 0.25), reason: 'pulled up, the list takes the whole screen');
    await shot(t, '5-list');

    await t.fling(find.text('Scan label'), const Offset(0, 700), 3000);
    await settle(t);
    await t.fling(find.text('Scan label'), const Offset(0, 700), 3000);
    await settle(t);
    expect(top(), greaterThan(screen * 0.8), reason: 'pulled down, the add buttons stay in reach');

    await t.tap(find.text('Type address'));
    await settle(t);
    expect(find.text('Or type an address'), findsOneWidget);
    await close(t);
  });

  testWidgets('a stop added after optimising shows the route needs it again', (t) async {
    final store = LocalStore(db);
    await store.upsert(Entities.route, 'r', {'orderMode': 'optimized'});
    Map<String, Object?> stop(int i) => {'routeId': 'r', 'sequence': i, 'lat': -33.89, 'lng': 151.17, 'locationStatus': 'exact', 'address': {'line1': 'Stop $i', 'countryCode': 'AU'}};
    await store.upsert(Entities.stop, 'a', {...stop(0), 'legSeconds': 60, 'legMeters': 500, 'legFrom': 'start'});
    await show(t, const RouteScreen());
    await settle(t);
    expect(find.text('Optimised'), findsOneWidget);
    await store.upsert(Entities.stop, 'b', stop(1));
    await settle(t);
    expect(find.text('Not optimised'), findsOneWidget);
    await close(t);
  });

  testWidgets('routes are in the side menu; picking one shows it and is remembered', (t) async {
    final store = LocalStore(db);
    await store.upsert(Entities.route, 'r2', {'name': 'Tuesday run', 'routeDate': '2020-01-07'});
    await store.upsert(Entities.stop, 's', {'routeId': 'r', 'address': {'line1': '12 King Street', 'countryCode': 'AU'}});
    await show(t, const RouteScreen());
    await settle(t);
    expect(find.text('Tuesday run'), findsOneWidget); // the newest
    expect(find.text('New route'), findsNothing);

    await t.tap(find.byTooltip('Routes'));
    await settle(t);
    expect(find.text('New route'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    await shot(t, '6-menu');
    await t.tap(find.text('Monday run'));
    await settle(t);
    expect(find.text('New route'), findsNothing);
    expect(find.text('Monday run'), findsOneWidget);
    expect(find.text('12 King Street'), findsOneWidget);
    expect(await db.getKv('open_route'), 'r');
    await close(t);

    await show(t, const RouteScreen()); // the next start
    await settle(t);
    expect(find.text('Monday run'), findsOneWidget);
    await close(t);
  });

  testWidgets('with no route, adding a stop starts today\'s', (t) async {
    await LocalStore(db).remove(Entities.route, 'r');
    await show(t, const RouteScreen());
    await settle(t);
    expect(find.textContaining('start today’s route'), findsOneWidget);
    await shot(t, '7-empty');
    await t.tap(find.text('Type address'));
    await settle(t);
    await t.enterText(find.byType(TextField), 'Blue gate');
    await settle(t);
    await t.tap(find.text('Add “Blue gate” as typed'));
    await settle(t);
    final route = (await db.select(db.routes).get()).single;
    expect((await db.select(db.stops).get()).single.routeId, route.id);
    await close(t);
  });

  test('today\'s route wins over an older one opened last, unless the driver just picked that', () async {
    final store = LocalStore(db);
    await store.upsert(Entities.route, 'old', {'name': 'Old', 'routeDate': '2020-01-05'});
    final routes = await Queries(db).watchRoutes().first; // r is 2020-01-06
    String? pick(String? opened, bool picked, String today) => routeToShow(routes, opened: opened, picked: picked, today: today);
    expect(pick('old', false, '2020-01-06'), 'r');
    expect(pick('old', true, '2020-01-06'), 'old');
    expect(pick('old', false, '2020-01-08'), 'old');
    expect(pick('deleted', true, '2020-01-08'), 'r');
    expect(routeToShow(const [], opened: 'r', picked: true, today: '2020-01-06'), isNull);
  });
}
