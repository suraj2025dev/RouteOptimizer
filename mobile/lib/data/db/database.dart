import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Columns every synced table shares. `version` is the server's version of the row (0 = never seen by the server).
mixin SyncColumns on Table {
  TextColumn get id => text()();
  IntColumn get version => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StopTypeRow')
class StopTypes extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get kind => text().withDefault(const Constant('custom'))();
  BoolColumn get builtIn => boolean().withDefault(const Constant(false))();
  TextColumn get color => text().withDefault(const Constant('#2E7D32'))();
  TextColumn get defaultOrderPin => text().withDefault(const Constant('none'))();
  IntColumn get defaultDwellSeconds => integer().nullable()();
  TextColumn get defaultWindowStart => text().nullable()();
  TextColumn get defaultWindowEnd => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('RouteRow')
class Routes extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get routeDate => text()(); // yyyy-MM-dd
  TextColumn get status => text().withDefault(const Constant('planning'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get startMode => text().withDefault(const Constant('gps'))();
  RealColumn get startLat => real().nullable()();
  RealColumn get startLng => real().nullable()();
  TextColumn get startAddress => text().nullable()();
  TextColumn get endMode => text().withDefault(const Constant('open'))();
  RealColumn get endLat => real().nullable()();
  RealColumn get endLng => real().nullable()();
  TextColumn get endAddress => text().nullable()();
  TextColumn get startTime => text().nullable()();
}

@DataClassName('StopRow')
class Stops extends Table with SyncColumns {
  TextColumn get routeId => text()();
  TextColumn get stopTypeId => text().nullable()();
  IntColumn get sequence => integer().withDefault(const Constant(0))();
  /// The address as JSON (line1, line2, locality, city, region, postcode, countryCode).
  TextColumn get address => text().withDefault(const Constant('{}'))();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  TextColumn get locationStatus => text().withDefault(const Constant('missing'))();
  TextColumn get recipientName => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get accessCode => text().withDefault(const Constant(''))();
  TextColumn get referenceNumber => text().withDefault(const Constant(''))();
  TextColumn get orderPin => text().withDefault(const Constant('none'))();
  IntColumn get dwellSeconds => integer().nullable()();
  /// JSON list of "HH:mm-HH:mm".
  TextColumn get timeWindows => text().withDefault(const Constant('[]'))();
  TextColumn get packageLongitudinal => text().withDefault(const Constant(''))();
  TextColumn get packageSide => text().withDefault(const Constant(''))();
  TextColumn get packageLevel => text().withDefault(const Constant(''))();
  TextColumn get packageSize => text().withDefault(const Constant(''))();
  IntColumn get packageCount => integer().withDefault(const Constant(1))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
}

/// Changes made on this phone that the server has not confirmed yet, in the order they were made.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get mutationId => text().unique()();
  TextColumn get entity => text()();
  TextColumn get op => text()();
  TextColumn get entityId => text()();
  /// JSON object of the changed fields.
  TextColumn get fields => text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Changes the server refused, kept so the driver can see why and retry or discard them.
@DataClassName('RejectionRow')
class Rejections extends Table {
  TextColumn get mutationId => text()();
  TextColumn get entity => text()();
  TextColumn get op => text()();
  TextColumn get entityId => text()();
  TextColumn get fields => text()();
  TextColumn get error => text()();
  TextColumn get message => text()();
  DateTimeColumn get rejectedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {mutationId};
}

/// Small key/value settings: sync cursor, cached map config, last known position.
@DataClassName('KvRow')
class Kv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [StopTypes, Routes, Stops, Outbox, Rejections, Kv])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'route_optimizer'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement('CREATE INDEX stops_route_ix ON stops (route_id, sequence)');
          await customStatement('CREATE INDEX stops_reference_ix ON stops (reference_number)');
          await customStatement('CREATE INDEX outbox_entity_ix ON outbox (entity_id)');
        },
      );

  Future<String?> getKv(String key) async =>
      (await (select(kv)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setKv(String key, String value) =>
      into(kv).insertOnConflictUpdate(KvCompanion.insert(key: key, value: value));

  Future<void> deleteKv(String key) => (delete(kv)..where((t) => t.key.equals(key))).go();

  /// Removes everything (sign-out): the next account must not see this driver's stops.
  Future<void> wipe() => transaction(() async {
        for (final t in allTables) {
          await delete(t).go();
        }
      });
}
