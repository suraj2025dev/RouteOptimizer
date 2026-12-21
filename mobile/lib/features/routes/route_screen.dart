import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address_formatter.dart';
import '../../data/db/database.dart';
import '../../data/queries.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../map/route_map.dart';
import '../stops/add_stop_screen.dart';
import '../stops/package_finder.dart';
import 'routes_screen.dart';

final routeProvider = StreamProvider.family<RouteRow?, String>((ref, id) => ref.watch(queriesProvider).watchRoute(id));
final stopsProvider = StreamProvider.family<List<StopRow>, String>((ref, id) => ref.watch(queriesProvider).watchStops(id));
final stopTypesProvider = StreamProvider<List<StopTypeRow>>((ref) => ref.watch(queriesProvider).watchStopTypes());

Color parseColor(String hex) => Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

class RouteScreen extends ConsumerWidget {
  const RouteScreen({super.key, required this.routeId});
  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(routeProvider(routeId)).value;
    final stops = ref.watch(stopsProvider(routeId));
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(route?.name ?? 'Route'),
          actions: [
            IconButton(
              icon: const Icon(Icons.inventory_2_outlined),
              tooltip: 'Find a package',
              onPressed: () => showPackageFinder(context, routeId),
            ),
          ],
          bottom: const TabBar(tabs: [Tab(icon: Icon(Icons.list), text: 'Stops'), Tab(icon: Icon(Icons.map), text: 'Map')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddStopScreen(routeId: routeId))),
          icon: const Icon(Icons.add_location_alt),
          label: const Text('Add stops'),
        ),
        body: Column(children: [
          const SyncBanner(),
          Expanded(
            child: stops.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(errorText(e))),
              data: (list) => TabBarView(physics: const NeverScrollableScrollPhysics(), children: [
                _StopList(routeId: routeId, stops: list),
                RouteMap(stops: list, onStopTap: (s) => context.push('/routes/$routeId/stops/${s.id}')),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _StopList extends ConsumerWidget {
  const _StopList({required this.routeId, required this.stops});
  final String routeId;
  final List<StopRow> stops;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (stops.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No stops yet. Tap “Add stops” to search an address or drop a pin.', textAlign: TextAlign.center)));
    }
    final types = {for (final t in ref.watch(stopTypesProvider).value ?? <StopTypeRow>[]) t.id: t};
    final missing = stops.where((s) => !s.hasLocation).length;
    final confirm = stops.where((s) => s.needsConfirm).length;
    return Column(children: [
      if (missing + confirm > 0)
        ListTile(
          dense: true,
          leading: const Icon(Icons.wrong_location_outlined),
          title: Text([
            if (confirm > 0) '$confirm stop${confirm == 1 ? '' : 's'} to confirm on the map',
            if (missing > 0) '$missing without a location',
          ].join(' · ')),
        ),
      Expanded(
        child: ReorderableListView.builder(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: stops.length,
          onReorderItem: (from, to) async {
            final list = [...stops];
            final item = list.removeAt(from);
            list.insert(to, item);
            await ref.read(stopActionsProvider).reorder(list);
            ref.read(syncEngineProvider).schedule();
          },
          itemBuilder: (_, i) => StopCard(key: ValueKey(stops[i].id), index: i, stop: stops[i], type: types[stops[i].stopTypeId], routeId: routeId),
        ),
      ),
    ]);
  }
}

class StopCard extends StatelessWidget {
  const StopCard({super.key, required this.index, required this.stop, required this.type, required this.routeId});
  final int index;
  final StopRow stop;
  final StopTypeRow? type;
  final String routeId;

  @override
  Widget build(BuildContext context) {
    final lines = AddressFormatter.lines(stop.addr);
    final theme = Theme.of(context);
    final color = type == null ? theme.colorScheme.primary : parseColor(type!.color);
    final chips = <Widget>[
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
