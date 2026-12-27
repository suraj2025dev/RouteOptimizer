import 'package:material_ui/material_ui.dart';

import '../../data/db/database.dart';

/// The two kinds of stop a driver chooses between.
abstract class StopKind {
  static const delivery = 'delivery';
  static const pickup = 'pickup';
}

/// The account's built-in type of a [kind]; null until the first sync has brought the types to this phone.
StopTypeRow? typeOfKind(List<StopTypeRow> types, String kind) => types.where((t) => t.kind == kind).firstOrNull;

class StopKindPicker extends StatelessWidget {
  const StopKindPicker({super.key, required this.pickup, required this.onChanged});
  final bool pickup;
  final void Function(bool pickup) onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: false, label: Text('Delivery'), icon: Icon(Icons.local_shipping_outlined)),
          ButtonSegment(value: true, label: Text('Pickup'), icon: Icon(Icons.unarchive_outlined)),
        ],
        selected: {pickup},
        onSelectionChanged: (s) => onChanged(s.first),
      );
}
