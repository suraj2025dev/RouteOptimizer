import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address.dart';
import '../../core/address/address_formatter.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../plans/plans.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';
import 'geocode.dart';
import 'label_camera.dart';
import 'label_parser.dart';
import 'label_reader.dart';
import 'stop_kind.dart';

/// Fast stop entry. Scanning labels comes first: scan, tap the matching address, scan the next one. Typing an address
/// works the same way. Each stop is added as a delivery and can be switched to a pickup right after.
class AddStopScreen extends ConsumerStatefulWidget {
  const AddStopScreen({super.key, required this.routeId, this.typing = false});
  final String routeId;

  /// Opens with the keyboard instead of the camera.
  final bool typing;

  @override
  ConsumerState<AddStopScreen> createState() => _AddStopScreenState();
}

class _AddStopScreenState extends ConsumerState<AddStopScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  List<GeocodeResult> _results = [];
  bool _searching = false;
  String? _error;
  int _added = 0;
  int _searchId = 0;

  /// Whether the camera fills the screen. It makes way for the results after a scan and while typing.
  late bool _camera = !widget.typing;

  /// Whether the address in the box came from a label, so the camera comes back once the stop is added.
  bool _scanned = false;
  bool _reading = false;

  /// Name, phone and reference read from a parcel label; added to the next stop, then cleared.
  LabelInfo? _label;

  /// The stop just added, shown with its Delivery or Pickup choice.
  ({String id, String text, bool approximate, bool missing, bool pickup})? _last;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus && _camera) setState(() => _camera = false);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _readLabel(String path) async {
    setState(() => _reading = true);
    try {
      final info = LabelParser.parse(await ref.read(labelReaderProvider).read(path));
      // The driver may have started typing meanwhile: leave that alone.
      if (!mounted || !_camera) return;
      if (info.addressText.isEmpty) {
        showSnack(context, 'No text found on the label. Move closer or turn on the light.');
        return;
      }
      setState(() {
        _label = info;
        _scanned = true;
        _camera = false;
        _text.text = info.addressText;
        _results = [];
        _error = null;
      });
      await _search(info.searches);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not read the label: ${errorText(e)}');
    } finally {
      unawaited(File(path).delete().then((_) {}, onError: (_) {}));
      if (mounted) setState(() => _reading = false);
    }
  }

  void _scanAgain() {
    _focus.unfocus();
    _clear();
    setState(() => _camera = true);
  }

  void _clear() {
    _debounce?.cancel();
    _searchId++; // an answer still on its way belongs to the old text
    setState(() {
      _text.clear();
      _label = null;
      _scanned = false;
      _results = [];
      _error = null;
      _searching = false;
    });
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    setState(() {}); // the "add as typed" row repeats the text
    if (v.trim().length < 3) {
      _searchId++;
      setState(() {
        _results = [];
        _error = null;
        _searching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _search([v.trim()]));
  }

  /// Tries each text in turn until one finds something.
  Future<void> _search(List<String> texts) async {
    _debounce?.cancel();
    final id = ++_searchId;
    setState(() => _searching = true);
    try {
      var found = <GeocodeResult>[];
      for (final q in texts) {
        found = await ref.read(geocoderProvider).search(q);
        if (id != _searchId || !mounted) return;
        if (found.isNotEmpty) break;
      }
      setState(() {
        _results = found;
        _error = found.isEmpty ? 'No match. Correct the address above or try fewer words.' : null;
      });
    } catch (e) {
      if (id == _searchId && mounted) {
        setState(() {
          _results = [];
          _error = errorText(e);
        });
      }
    } finally {
      if (id == _searchId && mounted) setState(() => _searching = false);
    }
  }

  /// A second tap while the first is being saved must not add the stop twice.
  bool _adding = false;

  Future<void> _add({required Address address, double? lat, double? lng, required String status}) async {
    if (_adding) return;
    _adding = true;
    try {
      await _addStop(address: address, lat: lat, lng: lng, status: status);
    } finally {
      _adding = false;
    }
  }

  Future<void> _addStop({required Address address, double? lat, double? lng, required String status}) async {
    final current = (ref.read(stopsProvider(widget.routeId)).value ?? const []).length;
    if (!await ensureRoom(context, ref, current: current)) return;
    final id = await ref.read(stopActionsProvider).addStop(
          routeId: widget.routeId,
          address: address,
          lat: lat,
          lng: lng,
          locationStatus: status,
          type: typeOfKind(ref.read(stopTypesProvider).value ?? const [], StopKind.delivery),
          extra: _label?.stopFields ?? const {},
        );
    ref.read(syncEngineProvider).schedule();
    if (!mounted) return;
    final backToCamera = _scanned;
    _clear();
    setState(() {
      _added++;
      _camera = backToCamera;
      _last = (id: id, text: AddressFormatter.singleLine(address), approximate: status == 'approximate', missing: lat == null, pickup: false);
    });
    backToCamera ? _focus.unfocus() : _focus.requestFocus();
  }

  Future<void> _setPickup(bool pickup) async {
    final last = _last!;
    final type = typeOfKind(ref.read(stopTypesProvider).value ?? const [], pickup ? StopKind.pickup : StopKind.delivery);
    if (type == null) return;
    setState(() => _last = (id: last.id, text: last.text, approximate: last.approximate, missing: last.missing, pickup: pickup));
    await ref.read(localStoreProvider).upsert(Entities.stop, last.id, {'stopTypeId': type.id});
    ref.read(syncEngineProvider).schedule();
  }

  Future<void> _undo() async {
    final id = _last!.id;
    setState(() {
      _last = null;
      _added--;
    });
    await ref.read(localStoreProvider).remove(Entities.stop, id);
    ref.read(syncEngineProvider).schedule();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(stopTypesProvider); // keep the types loaded for _add and _setPickup
    ref.watch(stopsProvider(widget.routeId));
    return Scaffold(
      appBar: AppBar(title: Text(_added == 0 ? 'Add stops' : 'Add stops ($_added added)'), actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ]),
      body: Column(children: [
        const SyncBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _text,
            focusNode: _focus,
            autofocus: widget.typing,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => v.trim().length >= 2 ? _search([v.trim()]) : null,
            decoration: InputDecoration(
              hintText: 'Or type an address',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searching
                  ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                  : _text.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Clear', icon: const Icon(Icons.clear), onPressed: _clear),
            ),
          ),
        ),
        if (_last != null && _text.text.isEmpty) _addedCard(context),
        Expanded(child: _camera ? LabelCamera(busy: _reading, onPhoto: _readLabel) : _resultList(context)),
      ]),
    );
  }

  Widget _addedCard(BuildContext context) {
    final last = _last!;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.check_circle, color: Colors.green.shade700),
            const SizedBox(width: 8),
            Expanded(child: Text(last.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall)),
            TextButton(onPressed: _undo, child: const Text('Undo')),
          ]),
          if (last.missing || last.approximate)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, right: 8),
              child: Text(
                last.missing ? 'No location yet. Open the stop from the list to set it.' : 'Only the street or area matched. Open the stop from the list to confirm its location.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          StopKindPicker(pickup: last.pickup, onChanged: _setPickup),
        ]),
      ),
    );
  }

  Widget _resultList(BuildContext context) {
    final typed = _text.text.trim();
    final label = [_label?.name, _label?.phone, _label?.reference].whereType<String>().join(' · ');
    return ListView(padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom), children: [
      if (label.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              avatar: const Icon(Icons.label_outline, size: 18),
              label: Text('From label: $label', overflow: TextOverflow.ellipsis),
              onDeleted: () => setState(() => _label = null),
            ),
          ),
        ),
      if (_error != null) Padding(padding: const EdgeInsets.all(16), child: Text(_error!)),
      for (final (i, r) in _results.indexed) ...[
        ListTile(
          key: ValueKey('search-result-$i'),
          leading: Icon(r.locationStatus == 'exact' ? Icons.location_on : Icons.location_searching,
              color: r.locationStatus == 'exact' ? null : Theme.of(context).colorScheme.tertiary),
          title: Text(r.lines.first, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text([...r.lines.skip(1), if (r.locationStatus != 'exact') 'Street or area match: confirm the location later'].join('\n')),
          trailing: const Icon(Icons.add),
          onTap: () => _add(address: r.address, lat: r.lat, lng: r.lng, status: r.locationStatus),
        ),
        const Divider(height: 1),
      ],
      if (typed.isNotEmpty && !_searching)
        ListTile(
          leading: const Icon(Icons.edit_note),
          title: Text('Add “$typed” as typed'),
          subtitle: const Text('Set its location later'),
          onTap: () => _add(address: Address(line1: typed, countryCode: ref.read(sessionProvider)?.countryCode ?? 'NP'), status: 'missing'),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: OutlinedButton.icon(
          onPressed: _scanAgain,
          icon: const Icon(Icons.document_scanner_outlined),
          label: Text(_scanned ? 'Scan again' : 'Scan a label'),
        ),
      ),
    ]);
  }
}
