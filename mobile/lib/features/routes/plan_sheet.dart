import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address_formatter.dart';
import '../../core/ids.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../map/pin_drop_screen.dart';

/// Start, end, start time, time at each stop and breaks for one route.
Future<void> showPlanSheet(BuildContext context, RouteRow route) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PlanSheet(route: route),
    );

class _PlanSheet extends ConsumerStatefulWidget {
  const _PlanSheet({required this.route});
  final RouteRow route;
  @override
  ConsumerState<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends ConsumerState<_PlanSheet> {
  late final RouteRow r = widget.route;
  late String _startMode = r.startMode;
  late double? _startLat = r.startLat, _startLng = r.startLng;
  late String? _startAddress = r.startAddress;
  late String _endMode = r.endMode;
  late double? _endLat = r.endLat, _endLng = r.endLng;
  late String? _endAddress = r.endAddress;
  late String? _startTime = r.startTime;
  late int _dwell = r.defaultDwellSeconds;
  late List<Map<String, dynamic>> _breaks = (jsonDecode(r.breaks) as List).cast<Map<String, dynamic>>();

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  TimeOfDay _parse(String? s, int h) => s == null ? TimeOfDay(hour: h, minute: 0) : TimeOfDay(hour: int.parse(s.substring(0, 2)), minute: int.parse(s.substring(3, 5)));

  Future<({double lat, double lng, String label})?> _pick(String title, double? lat, double? lng) async {
    final p = await Navigator.of(context).push<PinResult>(MaterialPageRoute(builder: (_) => PinDropScreen(title: title, initialLat: lat, initialLng: lng)));
    if (p == null) return null;
    final label = p.address == null ? '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}' : AddressFormatter.singleLine(p.address!);
    return (lat: p.lat, lng: p.lng, label: label);
  }

  Future<void> _addBreak() async {
    final start = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 12, minute: 0), helpText: 'Break can start from');
    if (start == null || !mounted) return;
    final end = await showTimePicker(context: context, initialTime: TimeOfDay(hour: (start.hour + 1) % 24, minute: start.minute), helpText: 'Break must start by');
    if (end == null || !mounted) return;
    if (_fmt(end).compareTo(_fmt(start)) < 0) return;
    final mins = await showDialog<int>(
      context: context,
      builder: (d) => SimpleDialog(title: const Text('How long?'), children: [
        for (final m in [10, 15, 20, 30, 45, 60]) SimpleDialogOption(onPressed: () => Navigator.pop(d, m), child: Text('$m minutes')),
      ]),
    );
    if (mins == null) return;
    setState(() => _breaks = [..._breaks, {'id': newId(), 'durationMinutes': mins, 'windowStart': _fmt(start), 'windowEnd': _fmt(end)}]);
  }

  Future<void> _save() async {
    await ref.read(localStoreProvider).upsert(Entities.route, r.id, {
      'startMode': _startMode,
      'startLat': _startMode == 'address' ? _startLat : null,
      'startLng': _startMode == 'address' ? _startLng : null,
      'startAddress': _startMode == 'address' ? _startAddress : null,
      'endMode': _endMode,
      'endLat': _endMode == 'address' ? _endLat : null,
      'endLng': _endMode == 'address' ? _endLng : null,
      'endAddress': _endMode == 'address' ? _endAddress : null,
      'startTime': _startTime,
      'defaultDwellSeconds': _dwell,
      'breaks': _breaks,
    });
    ref.read(syncEngineProvider).schedule();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget title(String t) => Padding(padding: const EdgeInsets.fromLTRB(0, 16, 0, 8), child: Text(t, style: theme.textTheme.titleMedium));
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (_, scroll) => ListView(controller: scroll, padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Expanded(child: Text('Plan settings', style: theme.textTheme.titleLarge)),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ]),
          title('Start'),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'gps', label: Text('Where I am'), icon: Icon(Icons.my_location)),
              ButtonSegment(value: 'address', label: Text('Fixed place'), icon: Icon(Icons.warehouse_outlined)),
            ],
            selected: {_startMode},
            onSelectionChanged: (s) async {
              if (s.first == 'address' && _startLat == null) {
                final p = await _pick('Start (depot)', null, null);
                if (p == null) return;
                setState(() {
                  _startLat = p.lat;
                  _startLng = p.lng;
                  _startAddress = p.label;
                });
              }
              setState(() => _startMode = s.first);
            },
          ),
          if (_startMode == 'address')
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(_startAddress ?? 'Choose the start'),
              trailing: TextButton(
                onPressed: () async {
                  final p = await _pick('Start (depot)', _startLat, _startLng);
                  if (p == null) return;
                  setState(() {
                    _startLat = p.lat;
                    _startLng = p.lng;
                    _startAddress = p.label;
                  });
                },
                child: const Text('Change'),
              ),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(_startTime == null ? 'Start time: now (or 08:00 for a future day)' : 'Start time: $_startTime'),
            trailing: Wrap(children: [
              if (_startTime != null) IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _startTime = null)),
              TextButton(
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: _parse(_startTime, 8));
                  if (t != null) setState(() => _startTime = _fmt(t));
                },
                child: const Text('Set'),
              ),
            ]),
          ),
          title('End'),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'open', label: Text('Last stop')),
              ButtonSegment(value: 'start', label: Text('Back to start')),
              ButtonSegment(value: 'address', label: Text('Other place')),
            ],
            selected: {_endMode},
            onSelectionChanged: (s) async {
              if (s.first == 'address' && _endLat == null) {
                final p = await _pick('End (home or depot)', null, null);
                if (p == null) return;
                setState(() {
                  _endLat = p.lat;
                  _endLng = p.lng;
                  _endAddress = p.label;
                });
              }
              setState(() => _endMode = s.first);
            },
          ),
          if (_endMode == 'address')
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.flag_outlined),
              title: Text(_endAddress ?? 'Choose the end'),
              trailing: TextButton(
                onPressed: () async {
                  final p = await _pick('End (home or depot)', _endLat, _endLng);
                  if (p == null) return;
                setState(() {
                  _endLat = p.lat;
                  _endLng = p.lng;
                  _endAddress = p.label;
                });
                },
                child: const Text('Change'),
              ),
            ),
          title('Time at each stop'),
          Row(children: [
            Expanded(
              child: Slider(
                value: (_dwell / 60).clamp(0, 30).toDouble(),
                min: 0,
                max: 30,
                divisions: 30,
                label: '${_dwell ~/ 60} min',
                onChanged: (v) => setState(() => _dwell = v.round() * 60),
              ),
            ),
            SizedBox(width: 64, child: Text('${_dwell ~/ 60} min')),
          ]),
          const Text('Used for stops that have no time of their own.'),
          title('Breaks'),
          for (final b in _breaks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.free_breakfast_outlined),
              title: Text('${b['durationMinutes']} min, starting ${b['windowStart']}–${b['windowEnd']}'),
              trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => _breaks = [..._breaks]..remove(b))),
            ),
          if (_breaks.length < 8) OutlinedButton.icon(onPressed: _addBreak, icon: const Icon(Icons.add), label: const Text('Add a break')),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
