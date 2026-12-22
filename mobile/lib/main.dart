import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/auth/token_store.dart';
import 'core/config.dart';
import 'core/crash_reporter.dart';
import 'data/db/database.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final tokens = TokenStore();
  await tokens.load();
  await CrashReporter.instance.init(accessToken: () => tokens.accessToken);
  final db = AppDatabase();
  if (AppConfig.allowServerChange) AppConfig.apiBaseUrl = await db.getKv('api_base_url') ?? AppConfig.builtInApiBaseUrl;
  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
    ],
    child: const RouteOptimizerApp(),
  ));
}
