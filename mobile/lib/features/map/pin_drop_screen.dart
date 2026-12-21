import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/address/address.dart';
import '../../providers.dart';
import '../../widgets/common.dart';
import '../stops/geocode.dart';
import 'map_config.dart';

/// What the driver chose on the pin screen: the exact point, and the address found there (when online).
class PinResult {
  PinResult(this.lat, this.lng, this.address);
  final double lat;
  final double lng;
  final Address? address;
}

/// Move the map until the pin sits on the door. The address under the pin is looked up when the map stops moving.
class PinDropScreen extends ConsumerStatefulWidget {
  const PinDropScreen({super.key, this.initialLat, this.initialLng, this.title = 'Drop a pin'});
  final double? initialLat;
  final double? initialLng;
  final String title;

  @override
  ConsumerState<PinDropScreen> createState() => _PinDropScreenState();
}

class _PinDropScreenState extends ConsumerState<PinDropScreen> {
  MapLibreMapController? _map;
  LatLng? _center;
  GeocodeResult? _found;
  bool _looking = false;
  String? _lookupError;
  int _lookupId = 0;

  Future<void> _lookup() async {
    final c = _map?.cameraPosition?.target;
    if (c == null) return;
    _center = c;
    final id = ++_lookupId;
    setState(() {
      _looking = true;
      _lookupError = null;
    });
    try {
      final r = await ref.read(geocoderProvider).reverse(c.latitude, c.longitude);
      if (id == _lookupId && mounted) setState(() => _found = r);
    } catch (e) {
      if (id == _lookupId && mounted) setState(() => _lookupError = errorText(e));
    } finally {
      if (id == _lookupId && mounted) setState(() => _looking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(mapConfigProvider).value ?? MapConfig.fallback;
    final pos = ref.watch(positionProvider).value;
    final start = widget.initialLat != null ? LatLng(widget.initialLat!, widget.initialLng!) : pos == null ? null : LatLng(pos.lat, pos.lng);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: start == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(children: [
              MapLibreMap(
                styleString: config.styleFor(Theme.of(context).brightness),
                initialCameraPosition: CameraPosition(target: start, zoom: widget.initialLat != null ? 17 : 15),
                myLocationEnabled: true,
                trackCameraPosition: true,
                onMapCreated: (m) => _map = m,
                onStyleLoadedCallback: _lookup,
                onCameraIdle: _lookup,
              ),
              // The pin's tip is the exact centre of the map.
              IgnorePointer(
                child: Center(
                  child: Padding(padding: const EdgeInsets.only(bottom: 48), child: Icon(Icons.location_on, size: 48, color: scheme.error)),
                ),
              ),
            ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_looking) const LinearProgressIndicator(),
            Text(
              _found?.label ?? _lookupError ?? (_looking ? 'Looking up the address…' : 'Move the map to put the pin on the spot.'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Use this spot'),
              onPressed: _center == null ? null : () => Navigator.pop(context, PinResult(_center!.latitude, _center!.longitude, _found?.address)),
            ),
          ]),
        ),
      ),
    );
  }
}
