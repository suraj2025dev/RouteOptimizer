import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address_formatter.dart';
import '../../data/db/database.dart';
import '../../data/queries.dart';
import '../../data/timeline.dart';
import '../../providers.dart';
import '../../sync/sync_engine.dart';
import '../../widgets/common.dart';
import '../map/route_map.dart';
import '../stops/add_stop_screen.dart';
import '../stops/package_finder.dart';
import 'current_route.dart';
import 'plan_sheet.dart';
import 'planning.dart';
import '../drive/drive_screen.dart';
import 'route_tools.dart';
import 'routes_screen.dart';

final routeProvider = StreamProvider.family<RouteRow?, String>((ref, id) => ref.watch(queriesProvider).watchRoute(id));
final stopsProvider = StreamProvider.family<List<StopRow>, String>((ref, id) => ref.watch(queriesProvider).watchStops(id));
final stopTypesProvider = StreamProvider<List<StopTypeRow>>((ref) => ref.watch(queriesProvider).watchStopTypes());

Color parseColor(String hex) => Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

/// The app's main screen: the current route on a map, with its stops as a list in a sheet over it. Drag the sheet down
/// for the map, up for the list. The other routes are in the side menu.
class RouteScreen extends ConsumerStatefulWidget {
  const RouteScreen({super.key});

  @override
  ConsumerState<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends ConsumerState<RouteScreen> {
  final _sheet = DraggableScrollableController();

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  bool _starting = false;

  /// Opens the add screen for the route on the map. With no route yet, today's is made first.
  Future<void> _add({required String? routeId, required bool typing}) async {
    var id = routeId;
    if (id == null) {
      if (_starting) return;
      _starting = true;
      try {
        final now = DateTime.now();
        id = await ref.read(stopActionsProvider).createRoute(defaultRouteName(now), now);
        await ref.read(currentRouteProvider.notifier).open(id);
        ref.read(syncEngineProvider).schedule();
      } finally {
        _starting = false;
      }
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddStopScreen(routeId: id!, typing: typing)));
  }

  void _moveSheet(double size) {
    if (_sheet.isAttached) _sheet.animateTo(size, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(routesListProvider);
    final opened = ref.watch(currentRouteProvider);
    final routeId = routeToShow(
      routes.value ?? const [],
      opened: opened,
      picked: ref.read(currentRouteProvider.notifier).picked,
      today: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final route = routes.value?.where((r) => r.route.id == routeId).firstOrNull?.route;
    // The map stays up while another route's stops load, so switching routes does not reload it.
    final AsyncValue<List<StopRow>> stops = routeId == null ? const AsyncData([]) : ref.watch(stopsProvider(routeId));
    final list = stops.value ?? const <StopRow>[];
    // Right after signing in, the driver's routes may still be on their way: don't offer to start a new one yet.
    ref.watch(syncStatusProvider);
    final sync = ref.read(syncEngineProvider).current;
    final firstSync = route == null && sync.phase == SyncPhase.syncing && sync.lastSynced == null;
    final date = route == null ? null : DateTime.tryParse(route.routeDate);
    return Scaffold(
      drawer: RoutesDrawer(shownId: routeId),
      // Swiping from the edge moves the map (or is Android's Back); the menu button opens the routes.
      drawerEnableOpenDragGesture: false,
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(icon: const Icon(Icons.menu), tooltip: 'Routes', onPressed: () => Scaffold.of(context).openDrawer()),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(route?.name ?? 'Route Optimizer', overflow: TextOverflow.ellipsis),
          if (date != null) Text(DateFormat.MMMEd().format(date), style: Theme.of(context).textTheme.bodySmall),
        ]),
        actions: [
          if (route != null) ...[
            IconButton(
              icon: const Icon(Icons.navigation_outlined),
              tooltip: 'Start driving',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DriveScreen(routeId: route.id))),
            ),
            IconButton(
              icon: const Icon(Icons.inventory_2_outlined),
              tooltip: 'Find a package',
              onPressed: () => showPackageFinder(context, route.id),
            ),
            RouteMenu(route: route, stops: list),
          ],
        ],
      ),
      body: Column(children: [
        const SyncBanner(),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            // Pulled down, the sheet still shows its handle and the two add buttons.
            final low = ((_sheetTop + MediaQuery.paddingOf(context).bottom) / box.maxHeight).clamp(0.05, 0.9);
            final middle = low > 0.45 ? low : 0.45;
            return Stack(children: [
              RouteMap(
                route: route,
                stops: list,
                bottomInset: box.maxHeight * middle,
                onStopTap: (s) => context.push('/routes/${s.routeId}/stops/${s.id}'),
                onDrawingChanged: (drawing) => _moveSheet(drawing ? low : middle),
              ),
              DraggableScrollableSheet(
                controller: _sheet,
                minChildSize: low,
                initialChildSize: middle,
                snap: true,
                snapSizes: [middle],
                maxChildSize: 1,
                builder: (context, scroll) => _StopSheet(
                  route: route,
                  stops: list,
                  loading: routes.isLoading || stops.isLoading || firstSync,
                  error: routes.error ?? stops.error,
                  scroll: scroll,
                  onAdd: ({required typing}) => _add(routeId: routeId, typing: typing),
                ),
              ),
            ]);
          }),
        ),
      ]),
    );
  }
}

/// Height of the part of the sheet that never scrolls away: the drag handle and the add buttons.
const _sheetTop = 84.0;

class _StopSheet extends ConsumerWidget {
  const _StopSheet({required this.route, required this.stops, required this.loading, required this.error, required this.scroll, required this.onAdd});
  final RouteRow? route;
  final List<StopRow> stops;
  final bool loading;
  final Object? error;
  final ScrollController scroll;
  final void Function({required bool typing}) onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: CustomScrollView(controller: scroll, slivers: [
        PinnedHeaderSliver(
          child: ColoredBox(
            color: scheme.surface,
            child: SizedBox(
              height: _sheetTop,
              child: Column(children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: scheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        onPressed: loading ? null : () => onAdd(typing: false),
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: const Text('Scan label'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        onPressed: loading ? null : () => onAdd(typing: true),
                        icon: const Icon(Icons.keyboard_outlined),
                        label: const Text('Type address'),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        ..._list(context, ref),
        SliverToBoxAdapter(child: SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom)),
      ]),
    );
  }

  List<Widget> _list(BuildContext context, WidgetRef ref) {
    final route = this.route;
    if (route == null || stops.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : Text(
                    error != null
                        ? errorText(error!)
                        : route == null
                            ? 'Scan a parcel label or type an address to start today’s route.'
                            : 'No stops yet. Scan a parcel label or type an address. The ⋮ menu can also import a file or take dictation.',
                    textAlign: TextAlign.center,
                  ),
          ),
        ),
      ];
    }
    final types = {for (final t in ref.watch(stopTypesProvider).value ?? <StopTypeRow>[]) t.id: t};
    final pos = ref.watch(positionProvider).value;
    final country = ref.watch(sessionProvider)?.countryCode ?? 'NP';
    final timeline = TimelineCalculator.compute(
      route: route,
      stops: stops.where((s) => s.status == 'pending').toList(),
      startSeconds: Planner.startSecondsOf(route),
      startLat: route.startMode == 'address' ? route.startLat : pos?.lat,
      startLng: route.startMode == 'address' ? route.startLng : pos?.lng,
      countryCode: country,
    );
    final eta = {for (final e in timeline.entries) e.stop.id: e};
    final breaksAfter = <String?, List<TimelineBreak>>{};
    for (final b in timeline.breaks) {
      breaksAfter.putIfAbsent(b.afterStopId, () => []).add(b);
    }
    final confirm = stops.where((s) => s.needsConfirm).length;
    return [
      SliverToBoxAdapter(child: _PlanHeader(route: route, stops: stops, timeline: timeline, confirm: confirm)),
      SliverReorderableList(
        itemCount: stops.length,
        // A dragged card floats above the sheet, outside its Material.
        proxyDecorator: (child, _, _) => Material(type: MaterialType.transparency, child: child),
        onReorderItem: (from, to) async {
          final list = [...stops];
          final item = list.removeAt(from);
          list.insert(to, item);
          await ref.read(stopActionsProvider).reorder(list);
          await ref.read(plannerProvider).markManual(route);
          ref.read(syncEngineProvider).schedule();
        },
        itemBuilder: (_, i) => Column(
          key: ValueKey(stops[i].id),
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i == 0) for (final b in breaksAfter[null] ?? const <TimelineBreak>[]) _BreakRow(b),
            StopCard(index: i, stop: stops[i], type: types[stops[i].stopTypeId], routeId: route.id, eta: eta[stops[i].id]),
            for (final b in breaksAfter[stops[i].id] ?? const <TimelineBreak>[]) _BreakRow(b),
          ],
        ),
      ),
    ];
  }
}

class _PlanHeader extends ConsumerStatefulWidget {
  const _PlanHeader({required this.route, required this.stops, required this.timeline, required this.confirm});
  final RouteRow route;
  final List<StopRow> stops;
  final Timeline timeline;
  final int confirm;
  @override
  ConsumerState<_PlanHeader> createState() => _PlanHeaderState();
}

class _PlanHeaderState extends ConsumerState<_PlanHeader> {
  bool _busy = false;

  Future<void> _optimize() async {
    setState(() => _busy = true);
    try {
      final r = await ref.read(plannerProvider).optimize(widget.route, widget.stops);
      if (!mounted) return;
      final notes = [
        ...r.warnings,
        if (r.unplanned > 0) '${r.unplanned} stop${r.unplanned == 1 ? '' : 's'} without a location stay at the end.',
      ];
      showSnack(context, notes.isEmpty ? 'Route optimised.' : notes.join(' '));
    } on StateError catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (e) {
      if (mounted) showSnack(context, errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.timeline;
    final theme = Theme.of(context);
    final optimized = widget.route.orderMode == 'optimized';
    final km = (t.totalMeters / 1000).toStringAsFixed(t.totalMeters < 10000 ? 1 : 0);
    final approx = t.anyEstimated ? '~' : '';
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Chip(
              avatar: Icon(optimized ? Icons.auto_awesome : Icons.pan_tool_alt_outlined, size: 16),
              label: Text(optimized ? 'Optimised' : 'Manual order'),
              visualDensity: VisualDensity.compact,
            ),
            const Spacer(),
            IconButton(tooltip: 'Plan settings', icon: const Icon(Icons.tune), onPressed: () => showPlanSheet(context, widget.route)),
            FilledButton.icon(
              onPressed: _busy ? null : _optimize,
              icon: _busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
              label: Text(_busy ? 'Optimising…' : 'Optimise'),
            ),
          ]),
          if (t.entries.isNotEmpty)
            Text(
              '${t.entries.length} stops · $approx$km km · drive $approx${TimelineCalculator.duration(t.driveSeconds)} · finish $approx${TimelineCalculator.clock(t.finish)}',
              style: theme.textTheme.bodyMedium,
            ),
          if (t.lateCount > 0)
            Text('${t.lateCount} stop${t.lateCount == 1 ? '' : 's'} will be late', style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600)),
          if (widget.confirm + t.unplanned > 0)
            Text(
              [
                if (widget.confirm > 0) '${widget.confirm} to confirm on the map',
                if (t.unplanned > 0) '${t.unplanned} without a location',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
        ]),
      ),
    );
  }
}

class _BreakRow extends StatelessWidget {
  const _BreakRow(this.b);
  final TimelineBreak b;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
        child: Row(children: [
          const Icon(Icons.free_breakfast_outlined, size: 18),
          const SizedBox(width: 8),
          Text('Break ${TimelineCalculator.clock(b.start)} · ${b.durationSeconds ~/ 60} min', style: Theme.of(context).textTheme.bodyMedium),
        ]),
      );
}

class StopCard extends StatelessWidget {
  const StopCard({super.key, required this.index, required this.stop, required this.type, required this.routeId, this.eta});
  final TimelineEntry? eta;
  final int index;
  final StopRow stop;
  final StopTypeRow? type;
  final String routeId;

  @override
  Widget build(BuildContext context) {
    final lines = AddressFormatter.lines(stop.addr);
    final theme = Theme.of(context);
    final color = type == null ? theme.colorScheme.primary : parseColor(type!.color);
    final e = eta;
    final chips = <Widget>[
      if (stop.status != 'pending')
        _chip(context, stop.status == 'delivered' ? 'Delivered' : 'Failed', stop.status == 'delivered' ? Colors.green : theme.colorScheme.error),
      if (e != null)
        _chip(
          context,
          '${e.estimated ? '~' : ''}${TimelineCalculator.clock(e.arrival)}${e.waitSeconds > 60 ? ' (wait ${e.waitSeconds ~/ 60}m)' : ''}',
          switch (e.status) {
            EtaStatus.late => theme.colorScheme.error,
            EtaStatus.atRisk => Colors.orange.shade800,
            EtaStatus.onTime || EtaStatus.early => Colors.green.shade700,
            EtaStatus.noWindow => theme.colorScheme.primary,
          },
          icon: switch (e.status) {
            EtaStatus.late => Icons.error_outline,
            EtaStatus.atRisk => Icons.warning_amber,
            EtaStatus.onTime || EtaStatus.early => Icons.check_circle_outline,
            EtaStatus.noWindow => Icons.access_time,
          },
        ),
      if (type != null && !type!.builtIn || type?.kind == 'pickup') _chip(context, type!.name, color),
      if (stop.orderPin != 'none') _chip(context, switch (stop.orderPin) { 'first' => 'First', 'last' => 'Last', _ => 'ASAP' }, theme.colorScheme.secondary),
      for (final w in stop.windows) _chip(context, w.replaceAll('-', '–'), theme.colorScheme.tertiary, icon: Icons.schedule),
      if (stop.packageLabel.isNotEmpty) _chip(context, stop.packageLabel, theme.colorScheme.outline, icon: Icons.inventory_2_outlined),
      if (stop.referenceNumber.isNotEmpty) _chip(context, '#${stop.referenceNumber}', theme.colorScheme.outline),
      if (stop.needsConfirm) _chip(context, 'Confirm location', theme.colorScheme.error, icon: Icons.wrong_location_outlined),
      if (!stop.hasLocation) _chip(context, 'No location', theme.colorScheme.error, icon: Icons.location_off_outlined),
    ];
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        onTap: () => context.push('/routes/$routeId/stops/${stop.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 16, backgroundColor: color, child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lines.first.isEmpty ? '(no address)' : lines.first, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                for (final l in lines.skip(1)) Text(l, style: theme.textTheme.bodyMedium),
                if (stop.recipientName.isNotEmpty) Text(stop.recipientName, style: theme.textTheme.bodySmall),
                if (chips.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Wrap(spacing: 6, runSpacing: 4, children: chips)),
              ]),
            ),
            ReorderableDragStartListener(index: index, child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_handle))),
          ]),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, String text, Color color, {IconData? icon}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) Padding(padding: const EdgeInsets.only(right: 4), child: Icon(icon, size: 14, color: color)),
          Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ]),
      );
}
