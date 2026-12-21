import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address.dart';
import '../../core/api/api_client.dart';
import '../../core/ids.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';
import '../stops/geocode.dart';
import 'import_logic.dart';
import '../plans/plans.dart';

final importTemplatesProvider = StreamProvider<List<ImportTemplateRow>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.importTemplates).watch();
});

/// Import stops from a manifest: CSV (read on the phone), Excel or PDF (read by the server), or a photo of a
/// printed list (read on the phone with ML Kit). The column mapping is remembered per header layout.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key, required this.routeId});
  final String routeId;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

enum _Stage { pick, map, running, done }

class _ImportScreenState extends ConsumerState<ImportScreen> {
  _Stage _stage = _Stage.pick;
  bool _busy = false;
  String? _sourceName;
  List<List<String>> _rows = [];
  bool _truncated = false;
  int _headerRow = 0; // 1 = first row is a header
  Map<String, int> _mapping = {};
  String? _templateId;
  bool _saveTemplate = true;

  // Progress of the import run.
  int _doneRows = 0, _exact = 0, _approx = 0, _missing = 0;
  bool _cancel = false;

  List<String> get _header => _headerRow == 1 && _rows.isNotEmpty
      ? _rows.first
      : List.generate(_width, (i) => 'Column ${i + 1}');
  List<List<String>> get _data => _headerRow == 1 ? _rows.skip(1).toList() : _rows;
  int get _width => _rows.fold(0, (w, r) => r.length > w ? r.length : w);

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['csv', 'txt', 'xlsx', 'xls', 'pdf']);
    if (file == null || !mounted) return;
    final ext = (file.extension ?? '').toLowerCase().replaceAll('.', '');
    await runGuarded(context, () async {
      setState(() => _busy = true);
      try {
        final bytes = await file.readAsBytes();
        if (bytes.length > 10 * 1024 * 1024) throw ApiException(413, 'too_large', 'That file is over 10 MB.');
        List<List<String>> rows;
        var truncated = false;
        if (ext == 'csv' || ext == 'txt') {
          rows = ImportLogic.cleanRows(Csv().decode(utf8.decode(bytes, allowMalformed: true)));
        } else {
          final res = await ref.read(apiProvider).postFile('/v1/import/parse', bytes, file.name) as Map<String, dynamic>;
          rows = ImportLogic.cleanRows(res['rows'] as List);
          truncated = res['truncated'] == true;
        }
        _load(file.name, rows, truncated);
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final img = await ImagePicker().pickImage(source: source, imageQuality: 90, maxWidth: 2400);
    if (img == null || !mounted) return;
    await runGuarded(context, () async {
      setState(() => _busy = true);
      final recognizer = TextRecognizer();
      try {
        final text = await recognizer.processImage(InputImage.fromFilePath(img.path));
        final lines = [for (final b in text.blocks) for (final l in b.lines) l.text];
        _load('Photo', ImportLogic.photoLinesToRows(lines), false);
      } finally {
        await recognizer.close();
        if (mounted) setState(() => _busy = false);
      }
    });
  }

  void _load(String name, List<List<String>> rows, bool truncated) {
    if (rows.isEmpty) {
      showSnack(context, 'No rows found in $name.');
      return;
    }
    _sourceName = name;
    _rows = rows;
    _truncated = truncated;
    // A saved mapping for this exact header wins; otherwise guess from the header.
    final templates = ref.read(importTemplatesProvider).value ?? [];
    final sig = ImportLogic.signature(rows.first);
    final saved = templates.where((t) => t.signature == sig).firstOrNull;
    if (saved != null) {
      _templateId = saved.id;
      _headerRow = saved.headerRow;
      _mapping = (jsonDecode(saved.mapping) as Map).map((k, v) => MapEntry(k as String, (v as num).toInt()));
    } else {
      _templateId = null;
      final guess = ImportLogic.guessMapping(rows.first);
      _headerRow = guess.isNotEmpty ? 1 : 0;
      _mapping = guess.isNotEmpty ? guess : (rows.first.length == 1 ? {'fullAddress': 0} : {});
    }
    setState(() => _stage = _Stage.map);
  }

  void _setColumn(int col, String? field) => setState(() {
        _mapping.removeWhere((_, v) => v == col);
        if (field != null) _mapping[field] = col;
      });

  Future<void> _run() async {
    final current = (ref.read(stopsProvider(widget.routeId)).value ?? const []).length;
    if (!await ensureRoom(context, ref, current: current, adding: _data.length)) return;
    final store = ref.read(localStoreProvider);
    if (_saveTemplate && _headerRow == 1) {
      await store.upsert(Entities.importTemplate, _templateId ?? newId(), {
        'name': _sourceName ?? 'Import',
        'signature': ImportLogic.signature(_rows.first),
        'mapping': _mapping,
        'headerRow': _headerRow,
      });
    }
    setState(() {
      _stage = _Stage.running;
      _doneRows = _exact = _approx = _missing = 0;
      _cancel = false;
    });
    final country = ref.read(sessionProvider)?.countryCode ?? 'NP';
    final types = ref.read(stopTypesProvider).value ?? const <StopTypeRow>[];
    final type = types.where((t) => t.kind == 'delivery').firstOrNull;
    final actions = ref.read(stopActionsProvider);
    final geocoder = ref.read(geocoderProvider);
    var offline = false;

    for (final row in _data) {
      if (_cancel || !mounted) break;
      final r = ImportLogic.rowToStop(row, _mapping, country);
      if (r.search.isEmpty && r.lat == null) {
        setState(() => _doneRows++);
        continue;
      }
      var address = Address.fromJson(r.fields['address'] as Map<String, dynamic>);
      double? lat = r.lat, lng = r.lng;
      var status = lat != null ? 'exact' : 'missing';
      if (lat == null && !offline) {
        try {
          final found = await geocoder.search(r.search);
          if (found.isNotEmpty) {
            final best = found.first;
            lat = best.lat;
            lng = best.lng;
            status = best.locationStatus;
            // A one-column address found exactly takes the tidy search result. Otherwise keep the manifest's
            // own wording (it often has house details the map lacks) and fill only what it left blank.
            if (_mapping.containsKey('fullAddress')) {
              if (status == 'exact') address = best.address.copyWith(line2: address.line2.isNotEmpty ? address.line2 : null);
            } else {
              address = address.fillFrom(best.address);
            }
          }
          await Future<void>.delayed(const Duration(milliseconds: 220));
        } on OfflineException {
          offline = true; // Keep importing; these stops are marked "Find location" for later.
        } on ApiException catch (e) {
          if (e.status == 429) await Future<void>.delayed(const Duration(seconds: 5));
        }
      }
      await actions.addStop(
        routeId: widget.routeId,
        address: address,
        lat: lat,
        lng: lng,
        locationStatus: status,
        type: type,
        extra: {...r.fields}..remove('address'),
      );
      if (!mounted) return;
      setState(() {
        _doneRows++;
        if (lat == null) {
          _missing++;
        } else if (status == 'exact') {
          _exact++;
        } else {
          _approx++;
        }
      });
    }
    ref.read(syncEngineProvider).schedule();
    if (mounted) setState(() => _stage = _Stage.done);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _stage != _Stage.running,
      child: Scaffold(
        appBar: AppBar(title: const Text('Import stops')),
        body: switch (_stage) {
          _Stage.pick => _pickView(),
          _Stage.map => _mapView(),
          _Stage.running || _Stage.done => _progressView(),
        },
      ),
    );
  }

  Widget _pickView() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Bring in a list of stops. Columns are matched to stop details, and the matching is remembered for next time.'),
          const SizedBox(height: 16),
          if (_busy) const LinearProgressIndicator(),
          Card(
            child: ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('Spreadsheet or PDF'),
              subtitle: const Text('CSV, Excel (.xlsx, .xls) or a PDF with a table. Up to 2,000 rows.'),
              enabled: !_busy,
              onTap: _pickFile,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Photo of a printed list'),
              subtitle: const Text('One address per line. Read on the phone, works offline.'),
              enabled: !_busy,
              onTap: () => _pickPhoto(ImageSource.camera),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Photo from the gallery'),
              enabled: !_busy,
              onTap: () => _pickPhoto(ImageSource.gallery),
            ),
          ),
        ],
      );

  Widget _mapView() {
    final header = _header;
    final preview = _data.take(3).toList();
    final usable = ImportLogic.isUsable(_mapping);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('${_data.length} rows from $_sourceName${_truncated ? ' (only the first 2,000 rows were read)' : ''}',
                  style: Theme.of(context).textTheme.titleMedium),
              if (_templateId != null)
                const Padding(padding: EdgeInsets.only(top: 4), child: Text('Using the column matching you saved for this layout.')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('First row is a header'),
                value: _headerRow == 1,
                onChanged: (v) => setState(() => _headerRow = v ? 1 : 0),
              ),
              const Divider(),
              for (var c = 0; c < header.length; c++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(header[c].isEmpty ? 'Column ${c + 1}' : header[c], style: const TextStyle(fontWeight: FontWeight.w600)),
                            for (final r in preview)
                              Text(c < r.length ? r[c] : '', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 170,
                        child: DropdownButton<String?>(
                          isExpanded: true,
                          value: _mapping.entries.where((e) => e.value == c).firstOrNull?.key,
                          hint: const Text('Skip'),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Skip')),
                            for (final f in importFields.entries)
                              DropdownMenuItem(value: f.key, child: Text(f.value, overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (v) => _setColumn(c, v),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_headerRow == 1)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Remember this matching for files with the same columns'),
                  value: _saveTemplate,
                  onChanged: (v) => setState(() => _saveTemplate = v ?? true),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!usable) const Text('Choose an address column (or latitude and longitude) to continue.'),
                const SizedBox(height: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.download_done),
                  label: Text('Add ${_data.length} stops'),
                  onPressed: usable ? _run : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _progressView() {
    final total = _data.length;
    final done = _stage == _Stage.done;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(done ? 'Import finished' : 'Finding addresses… $_doneRows of $total', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: total == 0 ? 1 : _doneRows / total),
          const SizedBox(height: 16),
          Text('Found exactly: $_exact'),
          Text('Street or area only (confirm the pin): $_approx'),
          Text('Not found (set the location by hand): $_missing'),
          const Spacer(),
          if (!done) OutlinedButton(onPressed: () => setState(() => _cancel = true), child: const Text('Stop here')),
          if (done) FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back to the route')),
        ],
      ),
    );
  }
}
