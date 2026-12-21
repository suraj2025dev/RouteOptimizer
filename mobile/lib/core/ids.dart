import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Time-ordered ids (UUIDv7), made on the phone so rows can be created offline.
String newId() => _uuid.v7();
