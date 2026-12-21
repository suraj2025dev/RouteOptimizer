import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers.dart';

/// Apps a driver can hand navigation to. "inApp" keeps them in Route Optimizer.
enum NavApp {
  inApp('In this app'),
  googleMaps('Google Maps'),
  waze('Waze'),
  here('HERE WeGo');

  const NavApp(this.label);
  final String label;
}

/// Driving preferences kept on this phone.
class DrivePrefs {
  const DrivePrefs({this.navApp = NavApp.inApp, this.batterySaver = false, this.voice = true});
  final NavApp navApp;
  final bool batterySaver;
  final bool voice;
}

class DrivePrefsNotifier extends AsyncNotifier<DrivePrefs> {
  @override
  Future<DrivePrefs> build() async {
    final db = ref.watch(databaseProvider);
    final app = await db.getKv('nav_app');
    return DrivePrefs(
      navApp: NavApp.values.where((a) => a.name == app).firstOrNull ?? NavApp.inApp,
      batterySaver: await db.getKv('battery_saver') == '1',
      voice: await db.getKv('nav_voice') != '0',
    );
  }

  Future<void> set({NavApp? navApp, bool? batterySaver, bool? voice}) async {
    final db = ref.read(databaseProvider);
    if (navApp != null) await db.setKv('nav_app', navApp.name);
    if (batterySaver != null) await db.setKv('battery_saver', batterySaver ? '1' : '0');
    if (voice != null) await db.setKv('nav_voice', voice ? '1' : '0');
    ref.invalidateSelf();
  }
}

final drivePrefsProvider = AsyncNotifierProvider<DrivePrefsNotifier, DrivePrefs>(DrivePrefsNotifier.new);

class Handoff {
  /// The link that opens [app] driving to the point. Tested in test/handoff_test.dart.
  static Uri uriFor(NavApp app, double lat, double lng) => switch (app) {
        NavApp.googleMaps => Uri.parse('google.navigation:q=$lat,$lng&mode=d'),
        NavApp.waze => Uri.parse('https://waze.com/ul?ll=$lat,$lng&navigate=yes'),
        NavApp.here => Uri.parse('here.directions://v1.0/mylocation/$lat,$lng'),
        NavApp.inApp => throw ArgumentError('inApp has no link'),
      };

  /// Opens the app; falls back to Google Maps in the browser if it is not installed. Returns false if nothing opened.
  static Future<bool> open(NavApp app, double lat, double lng) async {
    try {
      if (await launchUrl(uriFor(app, lat, lng), mode: LaunchMode.externalNonBrowserApplication)) return true;
    } catch (_) {}
    if (app == NavApp.waze) {
      // Waze's link also works in a browser, which offers to install the app.
      if (await launchUrl(uriFor(app, lat, lng), mode: LaunchMode.externalApplication)) return true;
    }
    return launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving'), mode: LaunchMode.externalApplication);
  }
}
