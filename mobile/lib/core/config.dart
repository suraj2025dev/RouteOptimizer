import 'package:flutter/foundation.dart';

/// Build-time settings. Pass with: flutter run --dart-define=API_BASE_URL=https://api.example.com
class AppConfig {
  static const builtInApiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:5080');

  /// Test builds let the driver point the app at another server (e.g. a computer on the same Wi-Fi) from the
  /// sign-in screen. Store builds always use [builtInApiBaseUrl].
  static const allowServerChange = bool.fromEnvironment('ALLOW_SERVER_CHANGE', defaultValue: !kReleaseMode);

  /// The server in use: [builtInApiBaseUrl], or the one chosen on the sign-in screen (set at start-up).
  static String apiBaseUrl = builtInApiBaseUrl;

  /// Supported countries, in the order shown to the driver.
  static const countries = {'NP': 'Nepal', 'AU': 'Australia'};

  /// Map centre before the first GPS fix, and the place used for sunrise/sunset until then.
  static const countryCentre = {
    'NP': (lat: 27.7103, lng: 85.3222, zoom: 12.0),
    'AU': (lat: -33.8688, lng: 151.2093, zoom: 11.0),
  };
}
