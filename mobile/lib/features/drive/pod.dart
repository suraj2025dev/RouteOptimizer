import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/ids.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../../core/location.dart';

/// Reasons a driver can pick when a stop fails. Keys match the server's list.
const failureReasons = <String, String>{
  'not_home': 'Not home',
  'wrong_address': 'Wrong address',
  'business_closed': 'Business closed',
  'refused': 'Refused',
  'no_access': 'No access / no safe place',
  'damaged': 'Damaged',
  'other': 'Other',
};

final podServiceProvider = Provider((ref) => PodService(ref));

/// Proof of delivery: photos and signature are saved on the phone first (works with no signal) and uploaded later.
class PodService {
  PodService(this.ref);
  final Ref ref;
  bool _uploading = false;

  /// When the server last refused a file, for example because its stop was deleted. Sending the photo again every
  /// minute would only use up the driver's data, but the stop can still turn up, so it is tried again later.
  final _refused = <String, DateTime>{};
  static const _retryRefusedAfter = Duration(hours: 1);

  AppDatabase get _db => ref.read(databaseProvider);

  Future<Directory> _dir() async {
    final d = Directory('${(await ref.read(documentsDirProvider)()).path}/pod');
    await d.create(recursive: true);
    return d;
  }

  Future<String> _keep(String stopId, String kind, Uint8List bytes, String ext) async {
    final id = newId();
    final path = '${(await _dir()).path}/$id.$ext';
    await File(path).writeAsBytes(bytes, flush: true);
    await _db.into(_db.podFiles).insert(PodFilesCompanion.insert(id: id, stopId: stopId, kind: kind, localPath: path, createdAt: DateTime.now().toUtc()));
    return id;
  }

  /// Takes a photo with the camera, sized for proof (about 200 KB). Null if cancelled.
  Future<String?> takePhoto(String stopId) async {
    final x = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, maxHeight: 1600, imageQuality: 70);
    if (x == null) return null;
    return _keep(stopId, 'photo', await x.readAsBytes(), 'jpg');
  }

  Future<String> saveSignature(String stopId, Uint8List png) => _keep(stopId, 'signature', png, 'png');

  Future<File?> localFile(String id) async {
    final row = await (_db.select(_db.podFiles)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final f = File(row.localPath);
    return f.existsSync() ? f : null;
  }

  /// Marks the stop delivered or failed with its proof, time and position.
  Future<void> complete(StopRow stop, {required bool delivered, String reason = '', String notes = '', String signedBy = '', List<String> photos = const [], String? signature}) async {
    Position? p;
    try {
      p = await Locator.current(timeLimit: const Duration(seconds: 5));
    } catch (_) {
      p = await Locator.lastKnown();
    }
    await ref.read(localStoreProvider).upsert(Entities.stop, stop.id, {
      'status': delivered ? 'delivered' : 'failed',
      'completedAt': DateTime.now().toUtc().toIso8601String(),
      'completedLat': p?.latitude,
      'completedLng': p?.longitude,
      'failureReason': delivered ? '' : reason,
      'podNotes': notes,
      'podSignedBy': signedBy,
      'podPhotos': photos,
      'podSignature': signature,
    });
    ref.read(syncEngineProvider).schedule(Duration.zero);
    unawaited(uploadPending());
  }

  /// Puts a completed stop back to pending (a mistaken tap). Its photos stay on the phone.
  Future<void> reopen(StopRow stop) async {
    await ref.read(localStoreProvider).upsert(Entities.stop, stop.id, {
      'status': 'pending', 'completedAt': null, 'completedLat': null, 'completedLng': null, 'failureReason': '',
    });
    ref.read(syncEngineProvider).schedule();
  }

  /// Uploads photos and signatures not yet on the server. Quiet on failure; retried by the regular sync.
  Future<void> uploadPending() async {
    if (_uploading) return;
    _uploading = true;
    try {
      final now = DateTime.now();
      final waiting = (await (_db.select(_db.podFiles)..where((t) => t.uploaded.equals(false))).get())
          .where((f) => _refused[f.id] == null || now.difference(_refused[f.id]!) >= _retryRefusedAfter)
          .toList();
      if (waiting.isEmpty) return;
      // The stop must reach the server before its files.
      await ref.read(syncEngineProvider).syncNow().catchError((_) {});
      for (final f in waiting) {
        final file = File(f.localPath);
        if (!file.existsSync()) continue;
        try {
          await ref.read(apiProvider).postFile('/v1/pod/${f.id}', await file.readAsBytes(), file.uri.pathSegments.last, fields: {'stopId': f.stopId, 'kind': f.kind});
          await (_db.update(_db.podFiles)..where((t) => t.id.equals(f.id))).write(const PodFilesCompanion(uploaded: Value(true)));
        } on OfflineException {
          return;
        } on ApiException catch (e) {
          // 400, 404: this file is the problem. Anything else (sign-in, server trouble) can pass, so try again soon.
          if (e.status == 400 || e.status == 404) _refused[f.id] = now;
        } catch (_) {
          // Try the others.
        }
      }
    } finally {
      _uploading = false;
    }
  }
}

/// A finger-drawn signature. [toPng] gives the image (black on white).
class SignaturePad extends StatefulWidget {
  const SignaturePad({super.key, required this.controller});
  final SignatureController controller;

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class SignatureController extends ChangeNotifier {
  final strokes = <List<Offset>>[];
  Size size = Size.zero;
  bool get isEmpty => strokes.every((s) => s.length < 2);

  void clear() {
    strokes.clear();
    notifyListeners();
  }

  Future<Uint8List?> toPng() async {
    if (isEmpty || size.isEmpty) return null;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFFFF));
    _SignaturePainter(strokes, const Color(0xFF000000)).paint(c, size);
    final img = await rec.endRecording().toImage(size.width.ceil(), size.height.ceil());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }
}

class _SignaturePadState extends State<SignaturePad> {
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return LayoutBuilder(builder: (_, box) {
      c.size = Size(box.maxWidth, box.maxHeight);
      return GestureDetector(
        onPanStart: (d) => setState(() => c.strokes.add([d.localPosition])),
        onPanUpdate: (d) => setState(() => c.strokes.last.add(d.localPosition)),
        child: DecoratedBox(
          decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
          child: CustomPaint(painter: _SignaturePainter(c.strokes, Colors.black), size: Size.infinite),
        ),
      );
    });
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes, this.color);
  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.length < 2) continue;
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final o in s.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Delivered or Failed, with proof. Pops true when saved.
class CompleteStopScreen extends ConsumerStatefulWidget {
  const CompleteStopScreen({super.key, required this.stop, required this.delivered});
  final StopRow stop;
  final bool delivered;

  @override
  ConsumerState<CompleteStopScreen> createState() => _CompleteStopScreenState();
}

class _CompleteStopScreenState extends ConsumerState<CompleteStopScreen> {
  final _notes = TextEditingController();
  final _signedBy = TextEditingController();
  final _sig = SignatureController();
  final _photos = <String>[];
  final _thumbs = <String, File>{};
  String? _reason;
  bool _saving = false;

  PodService get _pod => ref.read(podServiceProvider);

  @override
  void initState() {
    super.initState();
    _signedBy.text = widget.stop.recipientName;
  }

  @override
  void dispose() {
    _notes.dispose();
    _signedBy.dispose();
    _sig.dispose();
    super.dispose();
  }

  Future<void> _photo() async {
    try {
      final id = await _pod.takePhoto(widget.stop.id);
      if (id == null) return;
      final f = await _pod.localFile(id);
      setState(() {
        _photos.add(id);
        if (f != null) _thumbs[id] = f;
      });
    } catch (e) {
      if (mounted) showSnack(context, 'Could not take the photo. Allow the camera in Android settings.');
    }
  }

  Future<void> _save() async {
    if (!widget.delivered && _reason == null) {
      showSnack(context, 'Choose why the stop failed.');
      return;
    }
    setState(() => _saving = true);
    try {
      String? sigId;
      final png = await _sig.toPng();
      if (png != null) sigId = await _pod.saveSignature(widget.stop.id, png);
      await _pod.complete(
        widget.stop,
        delivered: widget.delivered,
        reason: _reason ?? '',
        notes: _notes.text.trim(),
        signedBy: png == null ? '' : _signedBy.text.trim(),
        photos: _photos,
        signature: sigId,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        showSnack(context, errorText(e));
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.delivered;
    return Scaffold(
      appBar: AppBar(title: Text(d ? 'Delivered' : 'Failed')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (!d) ...[
          Text('Why?', style: Theme.of(context).textTheme.titleMedium),
          Wrap(spacing: 8, children: [
            for (final r in failureReasons.entries)
              ChoiceChip(label: Text(r.value), selected: _reason == r.key, onSelected: (_) => setState(() => _reason = r.key)),
          ]),
          const SizedBox(height: 16),
        ],
        Row(children: [
          Text('Photos (${_photos.length}/5)', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          FilledButton.tonalIcon(onPressed: _photos.length >= 5 ? null : _photo, icon: const Icon(Icons.photo_camera), label: const Text('Take photo')),
        ]),
        if (_photos.isNotEmpty)
          SizedBox(
            height: 90,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final id in _photos)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Stack(children: [
                    if (_thumbs[id] != null) ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.file(_thumbs[id]!, width: 82, height: 82, fit: BoxFit.cover)),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton.filledTonal(
                        visualDensity: VisualDensity.compact,
                        iconSize: 16,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _photos.remove(id)),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        if (d) ...[
          const SizedBox(height: 16),
          Row(children: [
            Text('Signature', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            TextButton(onPressed: () => setState(_sig.clear), child: const Text('Clear')),
          ]),
          SizedBox(height: 160, child: SignaturePad(controller: _sig)),
          TextField(controller: _signedBy, decoration: const InputDecoration(labelText: 'Signed by')),
        ],
        const SizedBox(height: 12),
        TextField(controller: _notes, maxLines: 3, decoration: InputDecoration(labelText: d ? 'Notes (e.g. left at back door)' : 'Notes')),
        const SizedBox(height: 8),
        Text('The time and your position are saved with this.', style: Theme.of(context).textTheme.bodySmall),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            style: d ? null : FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: _saving ? null : _save,
            icon: Icon(d ? Icons.check_circle : Icons.cancel),
            label: Text(d ? 'Save as delivered' : 'Save as failed'),
          ),
        ),
      ),
    );
  }
}

/// The photo ids saved with a stop.
List<String> podPhotoIds(StopRow s) => (jsonDecode(s.podPhotos) as List).cast<String>();
