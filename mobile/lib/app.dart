import 'dart:async';

import 'package:app_links/app_links.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/auth_screens.dart';
import 'features/routes/route_screen.dart';
import 'features/routes/routes_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/stop_types/stop_types_screen.dart';
import 'features/stops/stop_editor_screen.dart';
import 'features/drive/pod.dart';
import 'features/plans/plans.dart';
import 'features/transfer/transfer_screens.dart';
import 'features/voice/voice_service.dart';
import 'providers.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  return GoRouter(
    refreshListenable: refresh,
    initialLocation: '/',
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider) != null;
      final onAuth = state.matchedLocation.startsWith('/auth');
      if (!signedIn && !onAuth) return '/auth/login';
      if (signedIn && onAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/auth/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/auth/forgot', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: '/', builder: (_, _) => const RoutesScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/plans', builder: (_, _) => const PlansScreen()),
      GoRoute(path: '/receive', builder: (_, s) => ReceiveStopsScreen(code: s.uri.queryParameters['code'])),
      GoRoute(path: '/stop-types', builder: (_, _) => const StopTypesScreen()),
      GoRoute(path: '/routes/:id', builder: (_, s) => RouteScreen(routeId: s.pathParameters['id']!)),
      GoRoute(path: '/routes/:id/stops/:stopId', builder: (_, s) => StopEditorScreen(routeId: s.pathParameters['id']!, stopId: s.pathParameters['stopId']!)),
    ],
  );
});

class RouteOptimizerApp extends ConsumerStatefulWidget {
  const RouteOptimizerApp({super.key});

  @override
  ConsumerState<RouteOptimizerApp> createState() => _RouteOptimizerAppState();
}

class _RouteOptimizerAppState extends ConsumerState<RouteOptimizerApp> with WidgetsBindingObserver {
  Timer? _periodic;
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Keep the phone current while the app is open: a sync every minute, plus one at start and on resume.
    _periodic = Timer.periodic(const Duration(minutes: 1), (_) => _sync());
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    // routeoptimizer://transfer/CODE (from the share link page or a QR code scanned with the phone camera).
    _links = AppLinks().uriLinkStream.listen((uri) {
      final code = transferCodeFrom(uri.toString());
      if (code != null && ref.read(sessionProvider) != null) ref.read(_routerProvider).push('/receive?code=$code');
    }, onError: (_) {});
  }

  void _sync() {
    if (ref.read(sessionProvider) == null) return;
    ref.read(syncEngineProvider).schedule(Duration.zero);
    unawaited(ref.read(voiceServiceProvider).uploadPending());
    unawaited(ref.read(podServiceProvider).uploadPending());
    // Purchases finished while the app was closed are delivered on start and checked with the server.
    ref.read(purchaseServiceProvider).start();
    ref.invalidate(planProvider);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void dispose() {
    _periodic?.cancel();
    _links?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(connectionProvider); // start listening to the network from the first frame
    return MaterialApp.router(
      title: 'Route Optimizer',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(_routerProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}
