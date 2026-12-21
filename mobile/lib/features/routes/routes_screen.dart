import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_store.dart';
import '../../data/queries.dart';
import '../../data/stop_actions.dart';
import '../../providers.dart';
import '../../widgets/common.dart';

final routesListProvider = StreamProvider<List<RouteSummary>>((ref) => ref.watch(queriesProvider).watchRoutes());
final stopActionsProvider = Provider((ref) => StopActions(ref.watch(localStoreProvider), ref.watch(queriesProvider)));

class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  Future<void> _newRoute(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, DateTime)>(context: context, builder: (_) => const RouteDialog());
    if (result == null) return;
    final id = await ref.read(stopActionsProvider).createRoute(result.$1, result.$2);
    ref.read(syncEngineProvider).schedule();
    if (context.mounted) context.push('/routes/$id');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Routes'), actions: [
        IconButton(icon: const Icon(Icons.move_to_inbox_outlined), tooltip: 'Receive stops', onPressed: () => context.push('/receive')),
        IconButton(icon: const Icon(Icons.settings), tooltip: 'Settings', onPressed: () => context.push('/settings')),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newRoute(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New route'),
      ),
      body: Column(children: [
        const SyncBanner(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(syncEngineProvider).syncNow(),
            child: routes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(errorText(e))),
              data: (list) => list.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 120),
                      Center(child: Text('No routes yet.\nTap “New route” to plan your first one.', textAlign: TextAlign.center)),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 96),
                      itemCount: list.length,
                      itemBuilder: (_, i) => _RouteTile(list[i]),
                    ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _RouteTile extends ConsumerWidget {
  const _RouteTile(this.s);
  final RouteSummary s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = DateTime.tryParse(s.route.routeDate);
    final dateText = date == null ? s.route.routeDate : DateFormat.MMMEd().format(date);
    return ListTile(
      leading: CircleAvatar(child: Text('${s.stopCount}')),
      title: Text(s.route.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$dateText · ${s.stopCount} stop${s.stopCount == 1 ? '' : 's'}${s.doneCount > 0 ? ' · ${s.doneCount} done' : ''}'),
      trailing: PopupMenuButton<String>(
        onSelected: (v) async {
          if (v == 'rename') {
            final r = await showDialog<(String, DateTime)>(
                context: context, builder: (_) => RouteDialog(initialName: s.route.name, initialDate: date));
            if (r != null) {
              final d = DateFormat('yyyy-MM-dd').format(r.$2);
              await ref.read(localStoreProvider).upsert(Entities.route, s.route.id, {'name': r.$1, 'routeDate': d});
              ref.read(syncEngineProvider).schedule();
            }
          } else if (v == 'delete') {
            final ok = await confirm(context, 'Delete “${s.route.name}”?', 'Its ${s.stopCount} stops are deleted too, on every phone.');
            if (ok) {
              await ref.read(localStoreProvider).remove(Entities.route, s.route.id);
              ref.read(syncEngineProvider).schedule();
            }
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'rename', child: Text('Rename or change date')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
      onTap: () => context.push('/routes/${s.route.id}'),
    );
  }
}

Future<bool> confirm(BuildContext context, String title, String body, {String action = 'Delete'}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

class RouteDialog extends StatefulWidget {
  const RouteDialog({super.key, this.initialName, this.initialDate});
  final String? initialName;
  final DateTime? initialDate;
  @override
  State<RouteDialog> createState() => _RouteDialogState();
}

class _RouteDialogState extends State<RouteDialog> {
  late DateTime _date = widget.initialDate ?? DateTime.now();
  late final _name = TextEditingController(text: widget.initialName ?? 'Route ${DateFormat.MMMd().format(DateTime.now())}');

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.initialName == null ? 'New route' : 'Edit route'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name'), autofocus: true, maxLength: 80),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(DateFormat.yMMMEd().format(_date)),
            onTap: () async {
              final d = await showDatePicker(
                  context: context, initialDate: _date, firstDate: DateTime(2024), lastDate: DateTime.now().add(const Duration(days: 365)));
              if (d != null) setState(() => _date = d);
            },
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (_name.text.trim().isEmpty) return;
              Navigator.pop(context, (_name.text.trim(), _date));
            },
            child: const Text('Save'),
          ),
        ],
      );
}
