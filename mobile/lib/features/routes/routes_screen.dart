import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_store.dart';
import '../../data/queries.dart';
import '../../data/stop_actions.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import 'current_route.dart';

final routesListProvider = StreamProvider<List<RouteSummary>>((ref) => ref.watch(queriesProvider).watchRoutes());
final stopActionsProvider = Provider((ref) => StopActions(ref.watch(localStoreProvider), ref.watch(queriesProvider)));

/// The side menu over the map: the driver's routes, then receiving stops and settings.
class RoutesDrawer extends ConsumerWidget {
  const RoutesDrawer({super.key, required this.shownId});

  /// The route on the map now.
  final String? shownId;

  Future<void> _newRoute(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, DateTime)>(context: context, builder: (_) => const RouteDialog());
    if (result == null) return;
    final id = await ref.read(stopActionsProvider).createRoute(result.$1, result.$2);
    ref.read(syncEngineProvider).schedule();
    await ref.read(currentRouteProvider.notifier).open(id);
    if (context.mounted) Navigator.pop(context);
  }

  void _go(BuildContext context, String path) {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.push(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesListProvider);
    return Drawer(
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Routes', style: Theme.of(context).textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton.icon(onPressed: () => _newRoute(context, ref), icon: const Icon(Icons.add), label: const Text('New route')),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(syncEngineProvider).syncNow(),
              child: routes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(errorText(e))),
                data: (list) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                    if (list.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No routes yet.', textAlign: TextAlign.center)),
                    for (final r in list) _RouteTile(r, shown: r.route.id == shownId),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(leading: const Icon(Icons.move_to_inbox_outlined), title: const Text('Receive stops'), onTap: () => _go(context, '/receive')),
          ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () => _go(context, '/settings')),
        ]),
      ),
    );
  }
}

class _RouteTile extends ConsumerWidget {
  const _RouteTile(this.s, {required this.shown});
  final RouteSummary s;
  final bool shown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = DateTime.tryParse(s.route.routeDate);
    final dateText = date == null ? s.route.routeDate : DateFormat.MMMEd().format(date);
    return ListTile(
      selected: shown,
      selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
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
      onTap: () {
        ref.read(currentRouteProvider.notifier).open(s.route.id);
        Navigator.pop(context);
      },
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

String defaultRouteName(DateTime day) => 'Route ${DateFormat.MMMd().format(day)}';

class RouteDialog extends StatefulWidget {
  const RouteDialog({super.key, this.initialName, this.initialDate});
  final String? initialName;
  final DateTime? initialDate;
  @override
  State<RouteDialog> createState() => _RouteDialogState();
}

class _RouteDialogState extends State<RouteDialog> {
  late DateTime _date = widget.initialDate ?? DateTime.now();
  late final _name = TextEditingController(text: widget.initialName ?? defaultRouteName(DateTime.now()));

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
