import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../map/pin_drop_screen.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';
import 'geocode.dart';
import 'label_parser.dart';
import '../plans/plans.dart';
import '../voice/dictate_screen.dart';

/// Fast stop entry: type, pick a result, the stop is added and the box is ready for the next address.
class AddStopScreen extends ConsumerStatefulWidget {
  const AddStopScreen({super.key, required this.routeId});
  final String routeId;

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
  String? _typeId;
  int _added = 0;
  int _searchId = 0;

  /// Name, phone and reference read from a parcel label; added to the next stop, then cleared.
  LabelInfo? _label;
  bool _scanning = false;

  Future<void> _scanLabel() async {
    final img = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 90, maxWidth: 2000);
    if (img == null || !mounted) return;
    setState(() => _scanning = true);
    final recognizer = TextRecognizer();
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(img.path));
      final info = LabelParser.parse([for (final b in text.blocks) for (final l in b.lines) l.text]);
      if (!mounted) return;
      if (info.addressText.isEmpty) {
        showSnack(context, 'No text found on the label. Try again in better light.');
        return;
      }
      setState(() {
        _label = info;
        _text.text = info.addressText;
      });
      await _search(info.addressText);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not read the label: ${errorText(e)}');
    } finally {
      await recognizer.close();
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    if (v.trim().length < 3) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(v.trim()));
  }

  Future<void> _search(String q) async {
    final id = ++_searchId;
    setState(() => _searching = true);
    try {
      final r = await ref.read(geocoderProvider).search(q);
      if (id == _searchId && mounted) {
        setState(() {
          _results = r;
          _error = r.isEmpty ? 'No match. Try fewer words, drop a pin, or type the address.' : null;
        });
      }
    } catch (e) {
      if (id == _searchId && mounted) {
        setState(() {
          _results = [];
          _error = '${errorText(e)} You can still drop a pin or type the address.';
        });
      }
    } finally {
      if (id == _searchId && mounted) setState(() => _searching = false);
    }
  }

  StopTypeRow? _type(List<StopTypeRow> types) =>
      types.where((t) => t.id == _typeId).firstOrNull ?? types.where((t) => t.kind == 'delivery').firstOrNull;

  Future<void> _add({required Address address, double? lat, double? lng, required String status}) async {
    final current = (ref.read(stopsProvider(widget.routeId)).value ?? const []).length;
    if (!await ensureRoom(context, ref, current: current)) return;
    final types = ref.read(stopTypesProvider).value ?? [];
    final id = await ref.read(stopActionsProvider).addStop(
          routeId: widget.routeId,
          address: address,
          lat: lat,
          lng: lng,
          locationStatus: status,
          type: _type(types),
          extra: _label?.stopFields ?? const {},
        );
    _label = null;
    ref.read(syncEngineProvider).schedule();
    if (!mounted) return;
    setState(() {
      _added++;
      _results = [];
      _error = null;
      _text.clear();
    });
    _focus.requestFocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(status == 'approximate' ? 'Added. Confirm its pin later: only the street or area matched.' : 'Stop added.'),
        action: SnackBarAction(label: 'Undo', onPressed: () => ref.read(localStoreProvider).remove(Entities.stop, id)),
      ));
  }

  String get _country => ref.read(sessionProvider)?.countryCode ?? 'NP';

  Future<void> _pin() async {
    final r = await Navigator.of(context).push<PinResult>(MaterialPageRoute(builder: (_) => const PinDropScreen()));
    if (r == null) return;
    // The address found under the pin, or what the driver typed when the lookup had nothing (or no signal).
    final address = r.address ?? Address(line1: _text.text.trim(), countryCode: _country);
    await _add(address: address, lat: r.lat, lng: r.lng, status: 'exact');
  }

  Future<void> _manual() async {
    final typed = _text.text.trim();
    if (typed.isEmpty) {
      showSnack(context, 'Type the address first.');
      return;
    }
    await _add(address: Address(line1: typed, countryCode: _country), status: 'missing');
  }

  @override
  Widget build(BuildContext context) {
    final types = ref.watch(stopTypesProvider).value ?? [];
    final current = _type(types);
    return Scaffold(
      appBar: AppBar(title: Text(_added == 0 ? 'Add stops' : 'Add stops ($_added added)'), actions: [
        IconButton(
          tooltip: 'Dictate several addresses',
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DictateScreen(routeId: widget.routeId))),
          icon: const Icon(Icons.mic_none),
        ),
        IconButton(
          tooltip: 'Scan a parcel label',
          onPressed: _scanning ? null : _scanLabel,
          icon: _scanning ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.document_scanner_outlined),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ]),
      body: Column(children: [
        const SyncBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _text,
            focusNode: _focus,
            autofocus: true,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => v.trim().length >= 2 ? _search(v.trim()) : null,
            decoration: InputDecoration(
              hintText: 'Search an address or place',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searching
                  ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                  : _text.text.isEmpty
                      ? null
                      : IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() {
                            _text.clear();
                            _label = null;
                            _results = [];
                            _error = null;
                          })),
            ),
          ),
        ),
        if (_label != null && _label!.stopFields.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InputChip(
              avatar: const Icon(Icons.label_outline, size: 18),
              label: Text('From label: ${[_label!.name, _label!.phone, _label!.reference].whereType<String>().join(' · ')}', overflow: TextOverflow.ellipsis),
              onDeleted: () => setState(() => _label = null),
            ),
          ),
        if (types.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              for (final t in types)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(t.name),
                    selected: t.id == current?.id,
                    avatar: CircleAvatar(backgroundColor: parseColor(t.color), radius: 6),
                    onSelected: (_) => setState(() => _typeId = t.id),
                  ),
                ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: _pin, icon: const Icon(Icons.push_pin_outlined), label: const Text('Drop a pin'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(onPressed: _manual, icon: const Icon(Icons.edit_note), label: const Text('Add as typed'))),
          ]),
        ),
        if (_error != null) Padding(padding: const EdgeInsets.all(16), child: Text(_error!)),
        Expanded(
          child: ListView.separated(
            itemCount: _results.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final r = _results[i];
              final approx = r.locationStatus != 'exact';
              return ListTile(
                key: ValueKey('search-result-$i'),
                leading: Icon(approx ? Icons.location_searching : Icons.location_on, color: approx ? Theme.of(context).colorScheme.tertiary : null),
                title: Text(r.lines.first, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text([...r.lines.skip(1), if (approx) 'Street or area match: confirm the pin later'].join('\n')),
                isThreeLine: r.lines.length > 2 || approx,
                onTap: () => _add(address: r.address, lat: r.lat, lng: r.lng, status: r.locationStatus),
              );
            },
          ),
        ),
      ]),
    );
  }
}
