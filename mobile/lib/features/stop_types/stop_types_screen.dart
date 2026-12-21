import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ids.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../providers.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';

const _palette = ['#1E88E5', '#F4511E', '#43A047', '#8E24AA', '#FDD835', '#00ACC1', '#6D4C41', '#E91E63', '#546E7A', '#3949AB'];

/// Delivery and Pickup are built in. Custom types carry presets that fill in new stops of that type.
class StopTypesScreen extends ConsumerWidget {
  const StopTypesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(stopTypesProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Stop types')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('New type'),
      ),
      body: ListView(children: [
        for (final t in types)
          ListTile(
            leading: CircleAvatar(backgroundColor: parseColor(t.color)),
            title: Text(t.name),
            subtitle: Text(_describe(t)),
            trailing: t.builtIn
                ? const Text('Built in')
                : IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (!await confirm(context, 'Delete “${t.name}”?', 'Stops of this type become plain deliveries.')) return;
                      await ref.read(localStoreProvider).remove(Entities.stopType, t.id);
                      ref.read(syncEngineProvider).schedule();
                    },
                  ),
            onTap: () => _edit(context, ref, t),
          ),
      ]),
    );
  }

  static String _describe(StopTypeRow t) {
    final parts = <String>[
      if (t.defaultOrderPin != 'none') 'Order: ${t.defaultOrderPin}',
      if (t.defaultDwellSeconds != null) '${(t.defaultDwellSeconds! / 60).round()} min at stop',
      if (t.defaultWindowStart != null) 'Arrive ${t.defaultWindowStart}–${t.defaultWindowEnd}',
    ];
    return parts.isEmpty ? 'No presets' : parts.join(' · ');
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, StopTypeRow? t) async {
    final result = await showDialog<Map<String, Object?>>(context: context, builder: (_) => _TypeDialog(type: t));
    if (result == null || result.isEmpty) return;
    await ref.read(localStoreProvider).upsert(Entities.stopType, t?.id ?? newId(), result);
    ref.read(syncEngineProvider).schedule();
  }
}

class _TypeDialog extends StatefulWidget {
  const _TypeDialog({this.type});
  final StopTypeRow? type;
  @override
  State<_TypeDialog> createState() => _TypeDialogState();
}

class _TypeDialogState extends State<_TypeDialog> {
  late final _name = TextEditingController(text: widget.type?.name ?? '');
  late final _dwell = TextEditingController(text: widget.type?.defaultDwellSeconds == null ? '' : '${(widget.type!.defaultDwellSeconds! / 60).round()}');
  late String _color = widget.type?.color ?? _palette[3];
  late String _pin = widget.type?.defaultOrderPin ?? 'none';
  late String? _start = widget.type?.defaultWindowStart;
  late String? _end = widget.type?.defaultWindowEnd;

  Future<String?> _time(String help, String? current) async {
    final parts = (current ?? '09:00').split(':');
    final t = await showTimePicker(context: context, helpText: help, initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])));
    return t == null ? null : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final builtIn = widget.type?.builtIn ?? false;
    return AlertDialog(
      title: Text(widget.type == null ? 'New stop type' : 'Edit stop type'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name'), maxLength: 40, enabled: !builtIn),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in _palette)
              GestureDetector(
                onTap: () => setState(() => _color = c),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: parseColor(c),
                  child: _color.toUpperCase() == c ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                ),
              ),
          ]),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _pin,
            decoration: const InputDecoration(labelText: 'Order in route'),
            items: const [
              DropdownMenuItem(value: 'none', child: Text('Any (optimiser decides)')),
              DropdownMenuItem(value: 'first', child: Text('First')),
              DropdownMenuItem(value: 'asap', child: Text('As soon as possible')),
              DropdownMenuItem(value: 'last', child: Text('Last')),
            ],
            onChanged: (v) => setState(() => _pin = v ?? 'none'),
          ),
          const SizedBox(height: 12),
          TextField(controller: _dwell, decoration: const InputDecoration(labelText: 'Minutes at stop (optional)'), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(_start == null ? 'No arrival window' : 'Arrive $_start–$_end')),
            if (_start != null) IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _start = _end = null)),
            TextButton(
              onPressed: () async {
                final s = await _time('Arrive after', _start);
                if (s == null) return;
                final e = await _time('Arrive before', _end ?? s);
                if (e == null || e.compareTo(s) <= 0) return;
                setState(() {
                  _start = s;
                  _end = e;
                });
              },
              child: const Text('Set'),
            ),
          ]),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            final mins = int.tryParse(_dwell.text.trim());
            Navigator.pop(context, <String, Object?>{
              if (!builtIn) 'name': name,
              'color': _color,
              'defaultOrderPin': _pin,
              'defaultDwellSeconds': mins == null ? null : (mins.clamp(0, 240) * 60),
              'defaultWindowStart': _start,
              'defaultWindowEnd': _end,
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
