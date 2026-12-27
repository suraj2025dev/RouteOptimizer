import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/queries.dart';
import '../../providers.dart';

/// The route the driver opened last on this phone. The map opens on it.
class CurrentRoute extends Notifier<String?> {
  static const _key = 'open_route';

  /// Whether the driver picked the route since the app started (then it stays, whatever its date).
  bool picked = false;

  @override
  String? build() {
    ref.watch(sessionProvider.select((p) => p?.id)); // another driver starts afresh
    picked = false;
    ref.read(databaseProvider).getKv(_key).then((id) {
      if (ref.mounted && !picked && id != null) state = id;
    });
    return null;
  }

  Future<void> open(String id) async {
    picked = true;
    state = id;
    await ref.read(databaseProvider).setKv(_key, id);
  }
}

final currentRouteProvider = NotifierProvider<CurrentRoute, String?>(CurrentRoute.new);

/// Which of [routes] (newest date first) the map shows: the one just picked; otherwise today's, preferring the one
/// opened last; otherwise the one opened last or the newest. Null when there are none.
String? routeToShow(List<RouteSummary> routes, {required String? opened, required bool picked, required String today}) {
  final last = routes.where((r) => r.route.id == opened).firstOrNull;
  if (last != null && (picked || last.route.routeDate == today)) return last.route.id;
  return (routes.where((r) => r.route.routeDate == today).firstOrNull ?? last ?? routes.firstOrNull)?.route.id;
}
