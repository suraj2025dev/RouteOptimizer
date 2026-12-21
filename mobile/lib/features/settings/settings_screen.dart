import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../providers.dart';
import '../plans/plans.dart';
import '../../sync/sync_engine.dart';
import '../../widgets/common.dart';
import '../routes/routes_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(sessionProvider);
    if (p == null) return const SizedBox.shrink();
    final session = ref.read(sessionProvider.notifier);
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final status = ref.watch(syncStatusProvider).value;
    final online = ref.watch(connectionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(children: [
        Consumer(builder: (context, ref, _) {
          final plan = ref.watch(planProvider).value ?? PlanStatus.free;
          return ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text('Plan: ${plan.label}${plan.inTrial ? ' (trial)' : ''}'),
            subtitle: Text(plan.stopsPerRoute == null ? 'Unlimited stops' : '${plan.stopsPerRoute} stops per route'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/plans'),
          );
        }),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(p.displayName.isEmpty ? 'Add your name' : p.displayName),
          subtitle: Text(p.email),
          onTap: () async {
            final c = TextEditingController(text: p.displayName);
            final name = await showDialog<String>(
              context: context,
              builder: (d) => AlertDialog(
                title: const Text('Your name'),
                content: TextField(controller: c, autofocus: true, maxLength: 80),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
                  FilledButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('Save')),
                ],
              ),
            );
            if (name != null && context.mounted) await runGuarded(context, () => session.updateProfile(displayName: name));
          },
        ),
        if (!p.emailConfirmed)
          ListTile(
            leading: const Icon(Icons.mark_email_unread_outlined),
            title: const Text('Confirm your e-mail'),
            subtitle: const Text('Enter the 6-digit code we sent you.'),
            onTap: () => _confirmEmail(context, ref),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.public),
          title: const Text('Country'),
          subtitle: const Text('Address search and address format'),
          trailing: DropdownButton<String>(
            value: p.countryCode,
            items: [for (final e in AppConfig.countries.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) => v == null ? null : runGuarded(context, () => session.updateProfile(countryCode: v)),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: const Text('Theme'),
          subtitle: const Text('Automatic switches to dark at sunset and back at sunrise.'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'auto', label: Text('Automatic'), icon: Icon(Icons.wb_twilight)),
              ButtonSegment(value: 'light', label: Text('Light'), icon: Icon(Icons.light_mode)),
              ButtonSegment(value: 'dark', label: Text('Dark'), icon: Icon(Icons.dark_mode)),
            ],
            selected: {p.themeMode},
            onSelectionChanged: (s) => runGuarded(context, () => session.updateProfile(themeMode: s.first)),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.label_outline),
          title: const Text('Stop types'),
          subtitle: const Text('Colours and presets for kinds of stops'),
          onTap: () => context.push('/stop-types'),
        ),
        const Divider(),
        ListTile(
          leading: Icon(online ? Icons.cloud_done_outlined : Icons.cloud_off),
          title: Text(online ? 'Connected' : 'Offline'),
          subtitle: Text([
            pending == 0 ? 'All changes uploaded' : '$pending change${pending == 1 ? '' : 's'} waiting to upload',
            if (status?.lastSynced != null) 'Last sync ${DateFormat.Hm().format(status!.lastSynced!)}',
          ].join(' · ')),
          trailing: status?.phase == SyncPhase.syncing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(onPressed: () => ref.read(syncEngineProvider).syncNow(), child: const Text('Sync now')),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          onTap: () async {
            final ok = await confirm(
              context,
              'Sign out?',
              pending > 0
                  ? '$pending change${pending == 1 ? ' has' : 's have'} not uploaded yet and will be lost. Connect first to keep them.'
                  : 'Your routes stay on the server; they download again when you sign in.',
              action: 'Sign out',
            );
            if (ok) await session.logout();
          },
        ),
        const AboutListTile(applicationName: 'Route Optimizer', aboutBoxChildren: [Text('Map data © OpenStreetMap contributors. Tiles by OpenFreeMap.')]),
      ]),
    );
  }

  Future<void> _confirmEmail(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController();
    final session = ref.read(sessionProvider.notifier);
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Confirm e-mail'),
        content: TextField(controller: c, autofocus: true, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: '6-digit code')),
        actions: [
          TextButton(
            onPressed: () async {
              if (await runGuarded(d, session.resendConfirmation) && d.mounted) showSnack(d, 'A new code is on its way.');
            },
            child: const Text('Send a new code'),
          ),
          FilledButton(
            onPressed: () async {
              if (await runGuarded(d, () => session.confirmEmail(c.text.trim())) && d.mounted) Navigator.pop(d);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
