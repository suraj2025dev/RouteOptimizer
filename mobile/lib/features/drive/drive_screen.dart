import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/address/address_formatter.dart';
import '../../data/db/database.dart';
import '../../data/queries.dart';
import '../../data/timeline.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../routes/planning.dart';
import '../routes/route_screen.dart';
import 'handoff.dart';
import 'navigation_screen.dart';
import 'pod.dart';

/// The on-the-road screen: progress, the next stop with Navigate / Delivered / Failed, then the rest.
class DriveScreen extends ConsumerStatefulWidget {
  const DriveScreen({super.key, required this.routeId});
  final String routeId;

  @override
  ConsumerState<DriveScreen> createState() => _DriveScreenState();
}

class _DriveScreenState extends ConsumerState<DriveScreen> {
  bool _optimizing = false;

  Future<void> _navigate(StopRow s) async {
    if (!s.hasLocation) {
      showSnack(context, 'This stop has no location yet. Set its pin first.');
      return;
    }
    final app = (ref.read(drivePrefsProvider).value ?? const DrivePrefs()).navApp;
    if (app != NavApp.inApp) {
      if (!await Handoff.open(app, s.lat!, s.lng!) && mounted) showSnack(context, 'Could not open ${app.label}.');
      return;
    }
    final arrived = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => NavigationScreen(stop: s)));
    if (arrived == true && mounted) await _complete(s, delivered: true);
  }

  Future<void> _complete(StopRow s, {required bool delivered}) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => CompleteStopScreen(stop: s, delivered: delivered)));
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(delivered ? 'Delivered.' : 'Marked failed.'),
          action: SnackBarAction(label: 'Undo', onPressed: () => ref.read(podServiceProvider).reopen(s)),
        ));
    }
  }

  Future<void> _reoptimize(RouteRow route, List<StopRow> stops) async {
    setState(() => _optimizing = true);
    try {
      final r = await ref.read(plannerProvider).optimize(route, stops, fromHere: true);
      if (mounted) showSnack(context, r.warnings.isEmpty ? 'Remaining stops re-planned from here.' : r.warnings.join(' '));
    } on StateError catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (e) {
      if (mounted) showSnack(context, errorText(e));
    } finally {
      if (mounted) setState(() => _optimizing = false);
    }
  }

  Future<void> _settings() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => Consumer(builder: (context, ref, _) {
        final p = ref.watch(drivePrefsProvider).value ?? const DrivePrefs();
        final n = ref.read(drivePrefsProvider.notifier);
        return SafeArea(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(16), children: [
            Text('Navigate with', style: Theme.of(context).textTheme.titleMedium),
            RadioGroup<NavApp>(
              groupValue: p.navApp,
              onChanged: (v) => n.set(navApp: v),
              child: Column(children: [for (final a in NavApp.values) RadioListTile<NavApp>(value: a, title: Text(a.label))]),
            ),
            SwitchListTile(
              value: p.batterySaver,
              onChanged: (v) => n.set(batterySaver: v),
              title: const Text('Battery saver'),
              subtitle: const Text('Fewer GPS updates and a dimmed screen between turns, for long shifts.'),
            ),
            SwitchListTile(value: p.voice, onChanged: (v) => n.set(voice: v), title: const Text('Spoken directions')),
          ]),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = ref.watch(routeProvider(widget.routeId)).value;
    final stops = ref.watch(stopsProvider(widget.routeId)).value ?? const <StopRow>[];
    final pos = ref.watch(positionProvider).value;
    final country = ref.watch(sessionProvider)?.countryCode ?? 'NP';
    final pending = stops.where((s) => s.status == 'pending').toList();
    final done = stops.where((s) => s.status != 'pending').toList()..sort((a, b) => (b.completedAt ?? '').compareTo(a.completedAt ?? ''));
    final timeline = route == null
        ? null
        : TimelineCalculator.compute(
            route: route,
            stops: pending,
            startSeconds: Planner.startSecondsOf(route, driving: true),
            startLat: pos?.lat,
            startLng: pos?.lng,
            countryCode: country,
          );
    final eta = {for (final e in timeline?.entries ?? const <TimelineEntry>[]) e.stop.id: e};
    final next = pending.firstOrNull;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(route?.name ?? 'Drive'),
        actions: [IconButton(tooltip: 'Driving settings', icon: const Icon(Icons.tune), onPressed: _settings)],
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        const SyncBanner(),
        // Live progress: done vs remaining, distance left and projected finish.
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('${done.length} of ${stops.length} done', style: theme.textTheme.titleMedium),
                const Spacer(),
                if (timeline != null && pending.isNotEmpty)
                  Text('${timeline.anyEstimated ? '~' : ''}${(timeline.totalMeters / 1000).toStringAsFixed(1)} km left · finish ${TimelineCalculator.clock(timeline.finish)}'),
              ]),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: stops.isEmpty ? 0 : done.length / stops.length, minHeight: 8, borderRadius: BorderRadius.circular(4)),
              if (pending.length > 1 && route != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _optimizing ? null : () => _reoptimize(route, stops),
                    icon: _optimizing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
                    label: const Text('Re-plan the rest from here'),
                  ),
                ),
            ]),
          ),
        ),
        if (next == null)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(stops.isEmpty ? 'No stops on this route.' : 'All stops done. Nice work!', textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
          )
        else
          _NextStop(
            stop: next,
            eta: eta[next.id],
            onNavigate: () => _navigate(next),
            onDelivered: () => _complete(next, delivered: true),
            onFailed: () => _complete(next, delivered: false),
          ),
        if (pending.length > 1) Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Up next', style: theme.textTheme.titleSmall)),
        for (final s in pending.skip(1))
          ListTile(
            dense: true,
            leading: CircleAvatar(radius: 14, child: Text('${stops.indexOf(s) + 1}', style: const TextStyle(fontSize: 12))),
            title: Text(AddressFormatter.singleLine(s.addr), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: eta[s.id] == null ? null : Text('ETA ${TimelineCalculator.clock(eta[s.id]!.arrival)}'),
            trailing: IconButton(icon: const Icon(Icons.navigation_outlined), tooltip: 'Navigate', onPressed: () => _navigate(s)),
          ),
        if (done.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('Done', style: theme.textTheme.titleSmall)),
        for (final s in done)
          ListTile(
            dense: true,
            leading: Icon(s.status == 'delivered' ? Icons.check_circle : Icons.cancel, color: s.status == 'delivered' ? Colors.green : theme.colorScheme.error),
            title: Text(AddressFormatter.singleLine(s.addr), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(s.status == 'failed' ? (failureReasons[s.failureReason] ?? 'Failed') : 'Delivered${podPhotoIds(s).isNotEmpty ? ' · ${podPhotoIds(s).length} photo(s)' : ''}${s.podSignature != null ? ' · signed' : ''}'),
            trailing: TextButton(onPressed: () => ref.read(podServiceProvider).reopen(s), child: const Text('Reopen')),
          ),
      ]),
    );
  }
}

class _NextStop extends StatelessWidget {
  const _NextStop({required this.stop, required this.eta, required this.onNavigate, required this.onDelivered, required this.onFailed});
  final StopRow stop;
  final TimelineEntry? eta;
  final VoidCallback onNavigate, onDelivered, onFailed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = AddressFormatter.lines(stop.addr).where((l) => l.isNotEmpty).toList();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Next stop', style: theme.textTheme.labelLarge),
          Text(lines.isEmpty ? '(no address)' : lines.first, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          for (final l in lines.skip(1)) Text(l),
          if (stop.recipientName.isNotEmpty) Text(stop.recipientName),
          if (eta != null) Text('ETA ${TimelineCalculator.clock(eta!.arrival)}${stop.windows.isNotEmpty ? ' · window ${stop.windows.join(', ')}' : ''}'),
          if (stop.packageLabel.isNotEmpty) Chip(avatar: const Icon(Icons.inventory_2_outlined, size: 16), label: Text(stop.packageLabel)),
          if (stop.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(stop.notes, style: theme.textTheme.bodySmall)),
          if (stop.accessCode.isNotEmpty) Text('Access code: ${stop.accessCode}', style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: FilledButton.icon(onPressed: onNavigate, icon: const Icon(Icons.navigation), label: const Text('Navigate'))),
            const SizedBox(width: 8),
            if (stop.phone.isNotEmpty) IconButton.outlined(tooltip: 'Call', onPressed: () => launchUrl(Uri(scheme: 'tel', path: stop.phone)), icon: const Icon(Icons.call)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white),
                onPressed: onDelivered,
                icon: const Icon(Icons.check),
                label: const Text('Delivered'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error, foregroundColor: theme.colorScheme.onError),
                onPressed: onFailed,
                icon: const Icon(Icons.close),
                label: const Text('Failed'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
