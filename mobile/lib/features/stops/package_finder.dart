import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address_formatter.dart';
import '../../data/db/database.dart';
import '../../data/queries.dart';
import '../../providers.dart';

/// Package Finder: type a reference number, name or phone and see where the parcel sits in the vehicle.
Future<void> showPackageFinder(BuildContext context, String routeId) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PackageFinder(routeId: routeId),
    );

class _PackageFinder extends ConsumerStatefulWidget {
  const _PackageFinder({required this.routeId});
  final String routeId;
  @override
  ConsumerState<_PackageFinder> createState() => _PackageFinderState();
}

class _PackageFinderState extends ConsumerState<_PackageFinder> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final stream = _q.trim().isEmpty ? null : ref.read(queriesProvider).searchStops(widget.routeId, _q);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Reference, name or phone', prefixIcon: Icon(Icons.inventory_2_outlined)),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: stream == null
                ? const Center(child: Text('Type part of a reference number, name or phone.'))
                : StreamBuilder<List<StopRow>>(
                    stream: stream,
                    builder: (_, snap) {
                      final list = snap.data ?? [];
                      if (list.isEmpty) return const Center(child: Text('No matching stop on this route.'));
                      return ListView(children: [
                        for (final s in list)
                          ListTile(
                            leading: const Icon(Icons.inventory_2),
                            title: Text(s.packageLabel.isEmpty ? 'Place not recorded' : s.packageLabel,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                            subtitle: Text([
                              if (s.referenceNumber.isNotEmpty) '#${s.referenceNumber}',
                              if (s.recipientName.isNotEmpty) s.recipientName,
                              AddressFormatter.singleLine(s.addr),
                            ].join(' · ')),
                            onTap: () {
                              Navigator.pop(context);
                              context.push('/routes/${widget.routeId}/stops/${s.id}');
                            },
                          ),
                      ]);
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
