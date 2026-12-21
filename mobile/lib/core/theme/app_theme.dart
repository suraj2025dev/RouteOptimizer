import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import 'solar.dart';

class AppTheme {
  static const seed = Color(0xFF1565C0);

  static ThemeData light() => _base(ColorScheme.fromSeed(seedColor: seed));

  /// Dark theme with high-contrast text for night driving.
  static ThemeData dark() => _base(ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark, surface: const Color(0xFF101418)));

  static ThemeData _base(ColorScheme scheme) => ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        visualDensity: VisualDensity.standard,
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
        listTileTheme: const ListTileThemeData(minVerticalPadding: 10),
        // Big touch targets: drivers tap with gloves or at arm's length on a mount.
        materialTapTargetSize: MaterialTapTargetSize.padded,
      );
}

/// Ticks every minute so the automatic theme switches at sunrise and sunset without a restart.
final _minuteTicker = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});

/// The theme mode to use now: the driver's choice, or light between sunrise and sunset where they are.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(sessionProvider)?.themeMode ?? 'auto';
  if (mode == 'light') return ThemeMode.light;
  if (mode == 'dark') return ThemeMode.dark;
  final now = ref.watch(_minuteTicker).value ?? DateTime.now();
  final pos = ref.watch(positionProvider).value;
  if (pos == null) return ThemeMode.system;
  return SolarTimes.isDay(now.toUtc(), pos.lat, pos.lng) ? ThemeMode.light : ThemeMode.dark;
});
