import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/database.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../import/import_screen.dart';
import '../voice/dictate_screen.dart';
import '../transfer/transfer_screens.dart';
import 'current_route.dart';
import 'plan_sheet.dart';
import 'planning.dart';
import 'routes_screen.dart';

/// The ⋮ menu on a route: plan settings, reverse, copy, carry over, import.
class RouteMenu extends ConsumerWidget {
  const RouteMenu({super.key, required this.route, required this.stops});
  final RouteRow route;
  final List<StopRow> stops;

  Future<void> _copy(BuildContext context, WidgetRef ref, {required bool unfinished}) async {
    final left = stops.where((s) => s.status != 'delivered').length;
    if (unfinished && left == 0) {
      showSnack(context, 'Every stop on this route was delivered: nothing to carry over.');
      return;
    }
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final r = await showDialog<(String, DateTime)>(
      context: context,
      builder: (_) => RouteDialog(
        initialName: unfinished ? '${route.name} (carried over)' : '${route.name} (copy)',
        initialDate: unfinished ? tomorrow : DateTime.now(),
      ),
    );
    if (r == null) return;
    final id = await ref.read(stopActionsProvider).copyRoute(route, stops, name: r.$1, date: r.$2, unfinishedOnly: unfinished);
    ref.read(syncEngineProvider).schedule();
    if (!context.mounted) return;
    showSnack(context, unfinished ? '$left unfinished stop${left == 1 ? '' : 's'} carried over to ${DateFormat.MMMEd().format(r.$2)}.' : 'Route copied.');
    await ref.read(currentRouteProvider.notifier).open(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
        onSelected: (v) async {
          switch (v) {
            case 'plan':
              await showPlanSheet(context, route);
            case 'reverse':
              await ref.read(plannerProvider).reverse(route, stops);
              if (context.mounted) showSnack(context, 'Route reversed. Times are estimates (~) until you optimise again.');
            case 'copy':
              await _copy(context, ref, unfinished: false);
            case 'carry':
              await _copy(context, ref, unfinished: true);
            case 'send':
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => SendStopsScreen(routeId: route.id)));
            case 'dictate':
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => DictateScreen(routeId: route.id)));
            case 'import':
              await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ImportScreen(routeId: route.id)));
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'plan', child: ListTile(leading: Icon(Icons.tune), title: Text('Start, end and breaks'))),
          PopupMenuItem(value: 'reverse', child: ListTile(leading: Icon(Icons.swap_vert), title: Text('Reverse order'))),
          PopupMenuItem(value: 'send', child: ListTile(leading: Icon(Icons.qr_code_2), title: Text('Send stops to another driver'))),
          PopupMenuItem(value: 'dictate', child: ListTile(leading: Icon(Icons.mic_none), title: Text('Dictate stops and recordings'))),
          PopupMenuItem(value: 'import', child: ListTile(leading: Icon(Icons.upload_file), title: Text('Import a file or photo'))),
          PopupMenuItem(value: 'copy', child: ListTile(leading: Icon(Icons.copy_all), title: Text('Duplicate route'))),
          PopupMenuItem(value: 'carry', child: ListTile(leading: Icon(Icons.redo), title: Text('Carry over unfinished stops'))),
        ],
      );
}
