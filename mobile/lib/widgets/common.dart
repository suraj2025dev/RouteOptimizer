import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/api_client.dart';
import '../providers.dart';
import '../sync/sync_engine.dart';

String errorText(Object e) => switch (e) {
      ApiException a => a.message,
      OfflineException _ => 'No connection. Check your signal and try again.',
      _ => 'Something went wrong. Try again.',
    };

void showSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(text)));

/// Runs [action] with a spinner flag, showing any error as a snackbar. Returns true when it worked.
Future<bool> runGuarded(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) showSnack(context, errorText(e));
    return false;
  }
}

/// A slim banner under the app bar: offline, syncing, unsent changes, or refused changes.
class SyncBanner extends ConsumerWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(connectionProvider);
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final status = ref.watch(syncStatusProvider).value;
    final rejections = ref.watch(_rejectionCount).value ?? 0;
    final scheme = Theme.of(context).colorScheme;

    String? text;
    Color? bg;
    IconData icon = Icons.cloud_off;
    if (!online) {
      text = pending > 0 ? 'Offline. $pending change${pending == 1 ? '' : 's'} saved on this phone and will upload later.' : 'Offline. Everything you do is saved on this phone.';
      bg = scheme.errorContainer;
    } else if (rejections > 0) {
      text = '$rejections change${rejections == 1 ? ' was' : 's were'} refused by the server. Tap to review.';
      bg = scheme.tertiaryContainer;
      icon = Icons.warning_amber;
    } else if (status?.phase == SyncPhase.error) {
      text = status?.message ?? 'Sync failed.';
      bg = scheme.tertiaryContainer;
      icon = Icons.sync_problem;
    }
    if (text == null) return const SizedBox.shrink();
    return Material(
      color: bg,
      child: InkWell(
        onTap: rejections > 0 ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RejectionsScreen())) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [Icon(icon, size: 18), const SizedBox(width: 8), Expanded(child: Text(text))]),
        ),
      ),
    );
  }
}

final _rejections = StreamProvider((ref) => ref.watch(queriesProvider).watchRejections());
final _rejectionCount = Provider<AsyncValue<int>>((ref) => ref.watch(_rejections).whenData((l) => l.length));

class RejectionsScreen extends ConsumerWidget {
  const RejectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(_rejections).value ?? [];
    final engine = ref.read(syncEngineProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Refused changes')),
      body: list.isEmpty
          ? const Center(child: Text('Nothing to review.'))
          : ListView(children: [
              for (final r in list)
                ListTile(
                  title: Text(r.message),
                  subtitle: Text('${r.op == 'delete' ? 'Delete' : 'Change'} of a ${r.entity.replaceAll('_', ' ')}'),
                  trailing: Wrap(children: [
                    TextButton(onPressed: () => engine.retryRejection(r.mutationId), child: const Text('Retry')),
                    TextButton(onPressed: () => engine.discardRejection(r.mutationId), child: const Text('Discard')),
                  ]),
                ),
            ]),
    );
  }
}
