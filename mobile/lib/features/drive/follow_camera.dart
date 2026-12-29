import 'dart:ui' show Offset;

/// Decides whether the driving map may follow the car, and at what zoom, from what the driver's fingers did.
///
/// Zooming keeps the map on the car at the driver's zoom. Dragging lets the driver look around until they re-centre.
/// The map never moves by itself while a finger is on it or it is still gliding afterwards.
class FollowCamera {
  /// The driver's own zoom; null for the automatic one.
  double? _zoom;
  bool _following = true;

  final _start = <int, Offset>{};
  bool _handled = false;
  bool _dragged = false;
  bool _doubleTapped = false;
  double? _zoomBefore;

  /// How far a finger moves before it is a drag and not a tap.
  static const _slop = 18.0;

  bool get touching => _start.isNotEmpty;

  /// The driver has moved the map since the last [recentre].
  bool get changed => !_following || _zoom != null;

  /// Touched, and not yet [settled].
  bool get handled => _handled;

  bool get canFollow => _following && !_handled;

  double zoomFor(double speed) => _zoom ?? (speed > 16 ? 15.5 : 16.5);

  void down(int pointer, Offset at, double? zoom) {
    if (!_handled) {
      _handled = true;
      _dragged = _doubleTapped = false;
      _zoomBefore = zoom;
    } else if (!touching) {
      _doubleTapped = true; // again before the map settled
    }
    _start[pointer] = at;
  }

  void move(int pointer, Offset at) {
    final from = _start[pointer];
    if (from != null && (at - from).distance > _slop) _dragged = true;
  }

  void up(int pointer) => _start.remove(pointer);

  /// The fingers are off and the map stands still at [zoom].
  void settled(double? zoom) {
    if (!_handled || touching) return;
    _handled = false;
    final before = _zoomBefore;
    final zoomed = zoom != null && before != null && (zoom - before).abs() > 0.05;
    if (zoomed && (_dragged || _doubleTapped)) {
      _zoom = zoom;
    } else if (_dragged) {
      _following = false;
    }
  }

  void recentre() {
    _zoom = null;
    _following = true;
    if (!touching) _handled = false;
  }
}
