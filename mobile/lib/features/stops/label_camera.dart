import 'dart:async';

import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:material_ui/material_ui.dart';

/// A live camera with one big button. It stays open between parcels, so the driver scans one label after another.
/// The camera is released when this widget goes away or the app is in the background.
class LabelCamera extends StatefulWidget {
  const LabelCamera({super.key, required this.busy, required this.onPhoto});

  /// True while the last photo is being read: the button shows a spinner.
  final bool busy;
  final void Function(String path) onPhoto;

  @override
  State<LabelCamera> createState() => _LabelCameraState();
}

class _LabelCameraState extends State<LabelCamera> with WidgetsBindingObserver {
  CameraController? _camera;
  bool _opening = false;
  bool _taking = false;
  bool _torch = false;
  String? _problem;
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // After a refusal, only try again by itself once the driver has been away (perhaps in the phone's settings).
      if (_camera == null) _open();
    } else if (state == AppLifecycleState.paused) {
      final c = _camera;
      if (c == null) return;
      setState(() {
        _camera = null;
        _torch = false;
      });
      unawaited(c.dispose());
    }
  }

  Future<void> _open() async {
    // The permission question itself pauses and resumes the app, so never open twice at once.
    if (_opening) return;
    _opening = true;
    CameraController? c;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('NoCamera', null);
      final back = cameras.where((d) => d.lensDirection == CameraLensDirection.back).firstOrNull ?? cameras.first;
      // 1080p: sharp enough for small print on a label, and quick to read.
      c = CameraController(back, ResolutionPreset.veryHigh, enableAudio: false);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _camera = c;
        _problem = null;
        _denied = false;
      });
    } catch (e) {
      unawaited(c?.dispose());
      if (!mounted) return;
      setState(() {
        _denied = e is CameraException && e.code.startsWith('CameraAccess');
        _problem = _denied ? 'Allow the camera to scan parcel labels, or type the address above.' : 'The camera is not available. Type the address above.';
      });
    } finally {
      _opening = false;
    }
  }

  Future<void> _shoot() async {
    final c = _camera;
    if (c == null || _taking) return;
    setState(() => _taking = true);
    try {
      final photo = await c.takePicture();
      if (mounted) widget.onPhoto(photo.path);
    } on CameraException {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('The photo did not work. Try again.')));
      }
    } finally {
      if (mounted) setState(() => _taking = false);
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _camera?.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _torch = !_torch);
    } on CameraException {
      // This phone has no light.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _camera;
    final waiting = _taking || widget.busy;
    if (_problem != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.no_photography_outlined, size: 48),
            const SizedBox(height: 12),
            Text(_problem!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            if (_denied) OutlinedButton(onPressed: Geolocator.openAppSettings, child: const Text('Open phone settings')),
            TextButton(onPressed: _open, child: const Text('Try again')),
          ]),
        ),
      );
    }
    return ColoredBox(
      color: Colors.black,
      child: Stack(fit: StackFit.expand, children: [
        if (c == null)
          const Center(child: CircularProgressIndicator())
        else
          ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(width: 1080, child: CameraPreview(c)),
            ),
          ),
        const Positioned(
          left: 16,
          right: 16,
          top: 12,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.all(Radius.circular(16))),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Text('Fill the screen with the address label', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const SizedBox(width: 48),
                Expanded(
                  child: Center(
                    heightFactor: 1,
                    child: FloatingActionButton.extended(
                      heroTag: 'scan-label',
                      onPressed: c == null || waiting ? null : _shoot,
                      icon: waiting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.document_scanner_outlined),
                      label: Text(waiting ? 'Reading…' : 'Scan label'),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: _torch ? 'Light off' : 'Light on',
                  onPressed: c == null ? null : _toggleTorch,
                  icon: Icon(_torch ? Icons.flash_on : Icons.flash_off),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
