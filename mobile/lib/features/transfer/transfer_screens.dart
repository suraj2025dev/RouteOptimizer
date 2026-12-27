import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/address/address_formatter.dart';
import '../../core/config.dart';
import '../../data/db/database.dart';
import '../../data/queries.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../plans/plans.dart';
import '../routes/current_route.dart';
import '../routes/route_screen.dart';
import '../routes/routes_screen.dart';

/// Pulls a transfer code out of whatever was scanned or typed: a bare code, the share link, or the app link.
String? transferCodeFrom(String raw) {
  final t = raw.trim();
  final m = RegExp(r'(?:/t/|transfer/)([A-Za-z0-9-]{6,14})').firstMatch(t);
  final c = (m?.group(1) ?? t).toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
  return RegExp(r'^[A-HJ-NP-Z2-9]{8}$').hasMatch(c) ? c : null;
}

/// Pick stops and hand them to another driver: QR code to scan, a link to send, or a CSV file.
class SendStopsScreen extends ConsumerStatefulWidget {
  const SendStopsScreen({super.key, required this.routeId});
  final String routeId;

  @override
  ConsumerState<SendStopsScreen> createState() => _SendStopsScreenState();
}

class _SendStopsScreenState extends ConsumerState<SendStopsScreen> {
  final _selected = <String>{};
  bool _busy = false;
  String? _code;

  String _link(String code) => '${AppConfig.apiBaseUrl}/t/$code';

  Future<void> _create() async {
    final plan = ref.read(planProvider).value ?? PlanStatus.free;
    if (!plan.canTransfer) {
      final go = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Standard plan'),
          content: const Text('Sending stops to another driver is part of Standard (14-day free trial). You can still export a file below.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('See plans')),
          ],
        ),
      );
      if (go == true && mounted) await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlansScreen()));
      return;
    }
    setState(() => _busy = true);
    await runGuarded(context, () async {
      // The stops must be on the server first.
      await ref.read(syncEngineProvider).syncNow();
      final r = await ref.read(apiProvider).post('/v1/transfers', body: {'stopIds': _selected.toList()}) as Map<String, dynamic>;
      setState(() => _code = r['code'] as String);
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _exportCsv(List<StopRow> stops) async {
    final rows = [
      ['Address', 'Recipient', 'Phone', 'Notes', 'Reference', 'Parcels', 'Window', 'Latitude', 'Longitude'],
      for (final s in stops)
        [AddressFormatter.singleLine(s.addr), s.recipientName, s.phone, s.notes, s.referenceNumber, s.packageCount, s.windows.firstOrNull ?? '', s.lat ?? '', s.lng ?? ''],
    ];
    final f = File('${(await getTemporaryDirectory()).path}/stops-${DateTime.now().millisecondsSinceEpoch}.csv');
    await f.writeAsString(Csv().encode(rows));
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'text/csv')], subject: 'Stops'));
  }

  @override
  Widget build(BuildContext context) {
    final stops = (ref.watch(stopsProvider(widget.routeId)).value ?? const <StopRow>[]).where((s) => s.status == 'pending').toList();
    final chosen = stops.where((s) => _selected.contains(s.id)).toList();
    if (_code != null) {
      final link = _link(_code!);
      return Scaffold(
        appBar: AppBar(title: const Text('Send stops')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          Text('Ask the other driver to open Route Optimizer, tap "Receive stops" and scan this.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Center(child: Container(color: Colors.white, padding: const EdgeInsets.all(12), child: QrImageView(data: link, size: 240))),
          const SizedBox(height: 12),
          SelectableText(_code!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 32, letterSpacing: 6, fontWeight: FontWeight.bold)),
          const Text('Works once, for 48 hours. The stops leave your route when they are received.', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => SharePlus.instance.share(ShareParams(text: '${chosen.length} stops for you in Route Optimizer: $link (code $_code)')),
            icon: const Icon(Icons.share),
            label: const Text('Send the link'),
          ),
        ]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('Send stops (${_selected.length})'), actions: [
        TextButton(
          onPressed: () => setState(() => _selected.length == stops.length ? _selected.clear() : _selected.addAll(stops.map((s) => s.id))),
          child: Text(_selected.length == stops.length && stops.isNotEmpty ? 'None' : 'All'),
        ),
      ]),
      body: ListView(children: [
        for (final s in stops)
          CheckboxListTile(
            value: _selected.contains(s.id),
            onChanged: (v) => setState(() => v == true ? _selected.add(s.id) : _selected.remove(s.id)),
            title: Text(AddressFormatter.singleLine(s.addr), maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: s.recipientName.isEmpty ? null : Text(s.recipientName),
          ),
        if (stops.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Text('No stops left to send.', textAlign: TextAlign.center)),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: chosen.isEmpty ? null : () => _exportCsv(chosen), icon: const Icon(Icons.description_outlined), label: const Text('Export file'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.icon(onPressed: chosen.isEmpty || _busy ? null : _create, icon: const Icon(Icons.qr_code_2), label: const Text('QR code'))),
          ]),
        ),
      ),
    );
  }
}

/// Scan or type a code from another driver, check the stops, and add them to a route.
class ReceiveStopsScreen extends ConsumerStatefulWidget {
  const ReceiveStopsScreen({super.key, this.code});
  final String? code;

  @override
  ConsumerState<ReceiveStopsScreen> createState() => _ReceiveStopsScreenState();
}

class _ReceiveStopsScreenState extends ConsumerState<ReceiveStopsScreen> {
  final _typed = TextEditingController();
  Map<String, dynamic>? _preview;
  String? _code;
  String? _routeId; // null: a new route for today
  bool _busy = false;
  bool _scanning = true;

  @override
  void initState() {
    super.initState();
    if (widget.code != null) {
      _scanning = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _open(widget.code!));
    }
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _open(String raw) async {
    final code = transferCodeFrom(raw);
    if (code == null) {
      showSnack(context, 'That is not a stop transfer code.');
      return;
    }
    if (_busy || code == _code) return;
    setState(() {
      _busy = true;
      _scanning = false;
    });
    await runGuarded(context, () async {
      final p = await ref.read(apiProvider).get('/v1/transfers/$code') as Map<String, dynamic>;
      setState(() {
        _code = code;
        _preview = p;
      });
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _accept() async {
    final count = _preview!['count'] as int;
    if (_routeId != null) {
      final current = (ref.read(stopsProvider(_routeId!)).value ?? const []).length;
      if (!await ensureRoom(context, ref, current: current, adding: count)) return;
    } else if (!await ensureRoom(context, ref, current: 0, adding: count)) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    final ok = await runGuarded(context, () async {
      final from = _preview!['fromName'] as String;
      final res = await ref.read(apiProvider).post('/v1/transfers/$_code/accept', body: {
        'routeId': ?_routeId,
        if (_routeId == null) 'routeName': 'From $from',
      }) as Map<String, dynamic>;
      await ref.read(syncEngineProvider).syncNow();
      await ref.read(currentRouteProvider.notifier).open(res['routeId'] as String); // show them on the map
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      showSnack(context, 'Added $count stops. Optimise the route to fit them in.');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(routesListProvider).value ?? const [];
    final p = _preview;
    return Scaffold(
      appBar: AppBar(title: const Text('Receive stops')),
      body: p == null
          ? Column(children: [
              if (_scanning)
                Expanded(
                  child: MobileScanner(onDetect: (cap) {
                    final v = cap.barcodes.firstOrNull?.rawValue;
                    if (v != null) _open(v);
                  }),
                )
              else
                const Spacer(),
              if (_busy) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(child: TextField(controller: _typed, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Or type the code'))),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _busy ? null : () => _open(_typed.text), child: const Text('Open')),
                ]),
              ),
            ])
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text('${p['fromName']} is sending you ${p['count']} stops', style: Theme.of(context).textTheme.titleLarge),
              if ((p['note'] as String).isNotEmpty) Text(p['note'] as String),
              const SizedBox(height: 12),
              for (final a in (p['addresses'] as List).cast<String>()) ListTile(dense: true, leading: const Icon(Icons.place_outlined), title: Text(a)),
              const Divider(),
              DropdownButtonFormField<String?>(
                initialValue: _routeId,
                decoration: const InputDecoration(labelText: 'Add them to'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('A new route for today')),
                  for (final r in routes) DropdownMenuItem(value: r.route.id, child: Text('${r.route.name} (${r.route.routeDate})')),
                ],
                onChanged: (v) => setState(() => _routeId = v),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: _busy ? null : _accept, icon: const Icon(Icons.download), label: Text('Receive ${p['count']} stops')),
            ]),
    );
  }
}
