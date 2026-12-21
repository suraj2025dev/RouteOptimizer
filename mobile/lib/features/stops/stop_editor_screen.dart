import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/address/address.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../data/queries.dart';
import '../../data/stop_actions.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../map/pin_drop_screen.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';

/// Everything about one stop. Only the fields the driver changed are saved (and synced), so an edit on another phone
/// to a different field is kept.
class StopEditorScreen extends ConsumerStatefulWidget {
  const StopEditorScreen({super.key, required this.routeId, required this.stopId});
  final String routeId;
  final String stopId;

  @override
  ConsumerState<StopEditorScreen> createState() => _StopEditorScreenState();
}

class _StopEditorScreenState extends ConsumerState<StopEditorScreen> {
  StopRow? _orig;
  final _c = <String, TextEditingController>{};
  String? _typeId;
  String _orderPin = 'none';
  List<String> _windows = [];
  String _long = '', _side = '', _level = '', _size = '';
  int _count = 1;
  double? _lat, _lng;
  String _locStatus = 'missing';
  String _country = '';

  static const _textFields = [
    'line1', 'line2', 'locality', 'city', 'region', 'postcode', 'recipientName', 'phone', 'notes', 'accessCode', 'referenceNumber', 'dwellMinutes',
  ];

  @override
  void initState() {
    super.initState();
    for (final f in _textFields) {
      _c[f] = TextEditingController();
    }
    ref.read(queriesProvider).getStop(widget.stopId).then((s) {
      if (s == null || !mounted) return;
      final a = s.addr;
      setState(() {
        _orig = s;
        _c['line1']!.text = a.line1;
        _c['line2']!.text = a.line2;
        _c['locality']!.text = a.locality;
        _c['city']!.text = a.city;
        _c['region']!.text = a.region;
        _c['postcode']!.text = a.postcode;
        _country = a.countryCode.isEmpty ? (ref.read(sessionProvider)?.countryCode ?? 'NP') : a.countryCode;
        _c['recipientName']!.text = s.recipientName;
        _c['phone']!.text = s.phone;
        _c['notes']!.text = s.notes;
        _c['accessCode']!.text = s.accessCode;
        _c['referenceNumber']!.text = s.referenceNumber;
        _c['dwellMinutes']!.text = s.dwellSeconds == null ? '' : '${(s.dwellSeconds! / 60).round()}';
        _typeId = s.stopTypeId;
        _orderPin = s.orderPin;
        _windows = s.windows;
        _long = s.packageLongitudinal;
        _side = s.packageSide;
        _level = s.packageLevel;
        _size = s.packageSize;
        _count = s.packageCount;
        _lat = s.lat;
        _lng = s.lng;
        _locStatus = s.locationStatus;
      });
    });
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _t(String f) => _c[f]!.text.trim();

  Address get _address => Address(
      line1: _t('line1'), line2: _t('line2'), locality: _t('locality'), city: _t('city'), region: _t('region'), postcode: _t('postcode'), countryCode: _country);

  Map<String, Object?> _changes() {
    final o = _orig!;
    final ch = <String, Object?>{};
    void cmp(String k, Object? now, Object? before) {
      if (now.toString() != before.toString()) ch[k] = now;
    }

    if (_address.encode() != Address.decode(o.address).encode()) {
      ch['address'] = _address.toJson();
    }
    cmp('recipientName', _t('recipientName'), o.recipientName);
    cmp('phone', _t('phone'), o.phone);
    cmp('notes', _t('notes'), o.notes);
    cmp('accessCode', _t('accessCode'), o.accessCode);
    cmp('referenceNumber', _t('referenceNumber'), o.referenceNumber);
    final mins = int.tryParse(_t('dwellMinutes'));
    cmp('dwellSeconds', mins == null ? null : mins * 60, o.dwellSeconds);
    cmp('stopTypeId', _typeId, o.stopTypeId);
    cmp('orderPin', _orderPin, o.orderPin);
    cmp('timeWindows', _windows, o.windows);
    cmp('packageLongitudinal', _long, o.packageLongitudinal);
    cmp('packageSide', _side, o.packageSide);
    cmp('packageLevel', _level, o.packageLevel);
    cmp('packageSize', _size, o.packageSize);
    cmp('packageCount', _count, o.packageCount);
    if (_lat != o.lat || _lng != o.lng || _locStatus != o.locationStatus) {
      ch['lat'] = _lat;
      ch['lng'] = _lng;
      ch['locationStatus'] = _locStatus;
    }
    return ch;
  }

  Future<void> _save() async {
    final mins = _t('dwellMinutes');
    if (mins.isNotEmpty && (int.tryParse(mins) == null || int.parse(mins) < 0 || int.parse(mins) > 240)) {
      showSnack(context, 'Time at stop must be 0 to 240 minutes.');
      return;
    }
    final ch = _changes();
    if (ch.isNotEmpty) {
      await ref.read(localStoreProvider).upsert(Entities.stop, widget.stopId, ch);
      ref.read(syncEngineProvider).schedule();
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickPin() async {
    final r = await Navigator.of(context)
        .push<PinResult>(MaterialPageRoute(builder: (_) => PinDropScreen(initialLat: _lat, initialLng: _lng, title: 'Confirm location')));
    if (r == null) return;
    setState(() {
      _lat = r.lat;
      _lng = r.lng;
      _locStatus = 'exact';
      // Fill an empty address from the pin; never overwrite what the driver typed.
      if (_address.isEmpty && r.address != null) {
        _c['line1']!.text = r.address!.line1;
        _c['line2']!.text = r.address!.line2;
        _c['locality']!.text = r.address!.locality;
        _c['city']!.text = r.address!.city;
        _c['region']!.text = r.address!.region;
        _c['postcode']!.text = r.address!.postcode;
      }
    });
  }

  Future<void> _addWindow() async {
    final start = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 9, minute: 0), helpText: 'Arrive after');
    if (start == null || !mounted) return;
    final end = await showTimePicker(context: context, initialTime: TimeOfDay(hour: (start.hour + 2) % 24, minute: start.minute), helpText: 'Arrive before');
    if (end == null) return;
    String f(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final w = '${f(start)}-${f(end)}';
    if (f(start).compareTo(f(end)) >= 0) {
      if (mounted) showSnack(context, 'The window must end after it starts.');
      return;
    }
    final next = [..._windows, w]..sort();
    for (var i = 1; i < next.length; i++) {
      if (next[i].substring(0, 5).compareTo(next[i - 1].substring(6)) < 0) {
        if (mounted) showSnack(context, 'Windows must not overlap.');
        return;
      }
    }
    if (next.length > 4) {
      if (mounted) showSnack(context, 'At most 4 windows.');
      return;
    }
    setState(() => _windows = next);
  }

  void _applyType(StopTypeRow? t) {
    setState(() {
      _typeId = t?.id;
      if (t == null) return;
      final p = StopActions.presetsOf(t);
      if (p['orderPin'] != null) _orderPin = p['orderPin'] as String;
      if (p['dwellSeconds'] != null) _c['dwellMinutes']!.text = '${((p['dwellSeconds'] as int) / 60).round()}';
      if (p['timeWindows'] != null && _windows.isEmpty) _windows = (p['timeWindows'] as List).cast<String>();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_orig == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final types = ref.watch(stopTypesProvider).value ?? [];
    final theme = Theme.of(context);
    Widget field(String key, String label, {TextInputType? kb, int lines = 1, String? helper}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: _c[key],
            keyboardType: kb,
            maxLines: lines,
            decoration: InputDecoration(labelText: label, helperText: helper),
          ),
        );
    Widget section(String title) => Padding(padding: const EdgeInsets.fromLTRB(0, 16, 0, 8), child: Text(title, style: theme.textTheme.titleMedium));
    Widget choice(String label, List<String> values, String current, void Function(String) set) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            SizedBox(width: 64, child: Text(label)),
            for (final v in values)
              ChoiceChip(
                label: Text(v[0].toUpperCase() + v.substring(1)),
                selected: current == v,
                onSelected: (sel) => setState(() => set(sel ? v : '')),
              ),
          ]),
        );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_changes().isEmpty) {
          Navigator.pop(context);
          return;
        }
        final discard = await confirm(context, 'Discard changes?', 'Your edits to this stop are not saved.', action: 'Discard');
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Stop'), actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete stop',
            onPressed: () async {
              if (!await confirm(context, 'Delete this stop?', 'It is removed from the route on every phone.')) return;
              await ref.read(localStoreProvider).remove(Entities.stop, widget.stopId);
              ref.read(syncEngineProvider).schedule();
              if (context.mounted) Navigator.pop(context);
            },
          ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            color: _locStatus == 'exact' ? null : theme.colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(_locStatus == 'exact' ? Icons.location_on : Icons.wrong_location_outlined),
              title: Text(switch (_locStatus) {
                'exact' => 'Location set',
                'approximate' => 'Location is approximate: confirm the pin',
                _ => 'No location yet',
              }),
              subtitle: _lat == null ? const Text('Drop a pin so this stop can be planned.') : Text('${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'),
              trailing: FilledButton.tonal(onPressed: _pickPin, child: Text(_lat == null ? 'Drop pin' : 'Adjust')),
            ),
          ),
          section('Address'),
          field('line1', _country == 'AU' ? 'Street address' : 'Street or tole'),
          field('line2', _country == 'AU' ? 'Unit, building' : 'Landmark, building'),
          Row(children: [
            Expanded(child: field('locality', _country == 'AU' ? 'Suburb' : 'Area / ward')),
            const SizedBox(width: 8),
            Expanded(child: field('city', _country == 'AU' ? 'City' : 'Municipality')),
          ]),
          Row(children: [
            Expanded(child: field('region', _country == 'AU' ? 'State' : 'District')),
            const SizedBox(width: 8),
            Expanded(child: field('postcode', 'Postcode', kb: TextInputType.number)),
          ]),
          section('Stop type and timing'),
          DropdownButtonFormField<String?>(
            initialValue: types.any((t) => t.id == _typeId) ? _typeId : null,
            decoration: const InputDecoration(labelText: 'Stop type'),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('Delivery (default)')),
              for (final t in types.where((t) => t.kind != 'delivery'))
                DropdownMenuItem<String?>(value: t.id, child: Row(children: [CircleAvatar(radius: 6, backgroundColor: parseColor(t.color)), const SizedBox(width: 8), Text(t.name)])),
            ],
            onChanged: (id) => _applyType(types.where((t) => t.id == id).firstOrNull),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'none', label: Text('Any')),
              ButtonSegment(value: 'first', label: Text('First')),
              ButtonSegment(value: 'asap', label: Text('ASAP')),
              ButtonSegment(value: 'last', label: Text('Last')),
            ],
            selected: {_orderPin},
            onSelectionChanged: (s) => setState(() => _orderPin = s.first),
          ),
          const SizedBox(height: 12),
          field('dwellMinutes', 'Time at stop (minutes)', kb: TextInputType.number, helper: 'Empty uses the default'),
          Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            const Text('Arrival windows:'),
            for (final w in _windows) InputChip(label: Text(w.replaceAll('-', '–')), onDeleted: () => setState(() => _windows = [..._windows]..remove(w))),
            ActionChip(avatar: const Icon(Icons.add, size: 18), label: const Text('Add window'), onPressed: _addWindow),
          ]),
          section('Package Finder'),
          choice('Where', PackageSlotValues.longitudinal, _long, (v) => _long = v),
          choice('Side', PackageSlotValues.side, _side, (v) => _side = v),
          choice('Level', PackageSlotValues.level, _level, (v) => _level = v),
          choice('Size', PackageSlotValues.size, _size, (v) => _size = v),
          Row(children: [
            const SizedBox(width: 64, child: Text('Parcels')),
            IconButton(onPressed: _count > 1 ? () => setState(() => _count--) : null, icon: const Icon(Icons.remove_circle_outline)),
            Text('$_count', style: theme.textTheme.titleMedium),
            IconButton(onPressed: _count < 999 ? () => setState(() => _count++) : null, icon: const Icon(Icons.add_circle_outline)),
          ]),
          field('referenceNumber', 'Reference / parcel ID'),
          section('Customer and notes'),
          field('recipientName', 'Recipient name'),
          Row(children: [
            Expanded(child: field('phone', 'Phone', kb: TextInputType.phone)),
            IconButton(
              tooltip: 'Call',
              icon: const Icon(Icons.call),
              onPressed: _t('phone').isEmpty ? null : () => launchUrl(Uri(scheme: 'tel', path: _t('phone'))),
            ),
            IconButton(
              tooltip: 'Text message',
              icon: const Icon(Icons.sms_outlined),
              onPressed: _t('phone').isEmpty ? null : () => launchUrl(Uri(scheme: 'sms', path: _t('phone'))),
            ),
          ]),
          field('accessCode', 'Gate or door code'),
          field('notes', 'Notes (safe place, instructions)', lines: 3),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

class PackageSlotValues {
  static const longitudinal = ['front', 'middle', 'rear'];
  static const side = ['left', 'right'];
  static const level = ['floor', 'shelf'];
  static const size = ['envelope', 'small', 'medium', 'large', 'box', 'bag'];
}
