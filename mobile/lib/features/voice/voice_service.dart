import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/address/address.dart';
import '../../core/api/api_client.dart';
import '../../core/config.dart';
import '../../core/ids.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';
import '../stops/geocode.dart';

final routeVoiceClipsProvider = StreamProvider.family<List<VoiceClipRow>, String>((ref, routeId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.voiceClips)
        ..where((t) => t.routeId.equals(routeId))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();
});

final voiceServiceProvider = Provider((ref) {
  final s = VoiceService(ref);
  ref.onDispose(s.dispose);
  return s;
});

/// Records dictation on the phone, keeps the file for playback, uploads it for voice-to-text when there is signal,
/// and turns the addresses in the text into stops.
class VoiceService {
  VoiceService(this.ref);
  final Ref ref;
  final _recorder = AudioRecorder();
  final _watch = Stopwatch();
  String? _recordingId;
  bool _uploading = false;

  AppDatabase get _db => ref.read(databaseProvider);
  LocalStore get _store => ref.read(localStoreProvider);

  bool get isRecording => _recordingId != null;
  Duration get elapsed => _watch.elapsed;
  Stream<Amplitude> amplitude() => _recorder.onAmplitudeChanged(const Duration(milliseconds: 120));

  static const maxLength = Duration(minutes: 10);

  /// Returns false if the microphone permission was refused.
  Future<bool> start() async {
    if (isRecording) return true;
    if (!await _recorder.hasPermission()) return false;
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/voice');
    await dir.create(recursive: true);
    final id = newId();
    // Mono AAC at 16 kHz: small files (about 0.2 MB a minute) and all Whisper needs.
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 32000, sampleRate: 16000, numChannels: 1),
      path: '${dir.path}/$id.m4a',
    );
    _recordingId = id;
    _watch
      ..reset()
      ..start();
    return true;
  }

  Future<void> cancel() async {
    if (!isRecording) return;
    await _recorder.cancel();
    _watch.stop();
    _recordingId = null;
  }

  /// Stops and saves the recording as a clip on [routeId]. Returns its id.
  Future<String?> stop(String routeId) async {
    final id = _recordingId;
    if (id == null) return null;
    final path = await _recorder.stop();
    _watch.stop();
    _recordingId = null;
    if (path == null || _watch.elapsed < const Duration(milliseconds: 700)) {
      if (path != null) await File(path).delete().catchError((_) => File(path));
      return null;
    }
    await _store.upsert(Entities.voiceClip, id, {'routeId': routeId, 'durationMs': _watch.elapsedMilliseconds});
    await (_db.update(_db.voiceClips)..where((t) => t.id.equals(id))).write(VoiceClipsCompanion(localPath: Value(path), status: const Value('pending')));
    return id;
  }

  Future<VoiceClipRow?> _clip(String id) => (_db.select(_db.voiceClips)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Uploads one clip and stores the text the server sends back. Returns the server's note, if any.
  Future<String?> upload(String id) async {
    final clip = await _clip(id);
    if (clip == null) return null;
    final path = clip.localPath;
    if (path == null || !File(path).existsSync()) {
      if (clip.status == 'pending') return 'The recording is no longer on this phone.';
      return null;
    }
    // The route must be on the server before its recording.
    await ref.read(syncEngineProvider).syncNow().catchError((_) {});
    final res = await ref.read(apiProvider).postFile('/v1/voice/$id/audio', await File(path).readAsBytes(), '$id.m4a',
        fields: {'routeId': clip.routeId, 'durationMs': '${clip.durationMs}'}) as Map<String, dynamic>;
    final status = res['status'] as String;
    final transcript = (res['transcript'] as String?) ?? '';
    await (_db.update(_db.voiceClips)..where((t) => t.id.equals(id))).write(VoiceClipsCompanion(
          status: Value(status),
          transcript: transcript.isNotEmpty && clip.transcript.isEmpty ? Value(transcript) : const Value.absent(),
        ));
    return res['message'] as String?;
  }

  /// Uploads every recording still waiting for text. Called by the app's regular sync; quiet on failure.
  Future<void> uploadPending() async {
    if (_uploading) return;
    _uploading = true;
    try {
      final waiting = await (_db.select(_db.voiceClips)..where((t) => t.status.isIn(['pending', 'uploaded']) & t.localPath.isNotNull())).get();
      for (final c in waiting) {
        try {
          await upload(c.id);
        } on OfflineException {
          return;
        } catch (_) {
          // Try the next one; this one is retried on the next round.
        }
      }
    } finally {
      _uploading = false;
    }
  }

  /// Lets the driver fix the text by hand (also when voice-to-text is not available).
  Future<void> setTranscript(String id, String text) => _store.upsert(Entities.voiceClip, id, {'transcript': text});

  /// Adds one stop per address (searched in order, at most 4 a second), linked to the clip, then marks the clip done.
  /// Returns (found, not found).
  Future<(int, int)> createStops(String clipId, String routeId, List<String> addresses, {void Function(int done)? progress}) async {
    final country = ref.read(sessionProvider)?.countryCode ?? 'NP';
    final types = ref.read(stopTypesProvider).value ?? const <StopTypeRow>[];
    final type = types.where((t) => t.kind == 'delivery').firstOrNull;
    final actions = ref.read(stopActionsProvider);
    var found = 0, missing = 0, offline = false;
    for (var i = 0; i < addresses.length; i++) {
      final text = addresses[i];
      GeocodeResult? best;
      if (!offline) {
        try {
          final r = await ref.read(geocoderProvider).search(text);
          best = r.firstOrNull;
          await Future<void>.delayed(const Duration(milliseconds: 220));
        } on OfflineException {
          offline = true;
        } catch (_) {}
      }
      await actions.addStop(
        routeId: routeId,
        address: best?.address ?? Address(line1: text, countryCode: country),
        lat: best?.lat,
        lng: best?.lng,
        locationStatus: best?.locationStatus ?? 'missing',
        type: type,
        extra: {'voiceClipId': clipId},
      );
      best == null ? missing++ : found++;
      progress?.call(i + 1);
    }
    await _store.upsert(Entities.voiceClip, clipId, {'stopsCreated': true});
    ref.read(syncEngineProvider).schedule();
    return (found, missing);
  }

  /// Where to play a clip from: the file on this phone, or the server (for clips recorded on another phone).
  ({String? file, String? url, Map<String, String> headers}) source(VoiceClipRow c) {
    if (c.localPath != null && File(c.localPath!).existsSync()) return (file: c.localPath, url: null, headers: const {});
    final token = ref.read(tokenStoreProvider).accessToken;
    return (file: null, url: '${AppConfig.apiBaseUrl}/v1/voice/${c.id}/audio', headers: {if (token != null) 'authorization': 'Bearer $token'});
  }

  void dispose() => unawaited(_recorder.dispose());
}
