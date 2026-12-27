// End-to-end test on a real phone or emulator against a running server.
//   flutter test integration_test --dart-define=API_BASE_URL=https://route.nephoenix.com
// It signs up a throw-away account, plans a short Kathmandu route, optimises it, then deletes the account,
// so it leaves nothing behind on the server.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:route_optimizer/main.dart' as app;

Future<void> pumpUntil(WidgetTester t, Finder f, {Duration timeout = const Duration(seconds: 30)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 250));
    if (f.evaluate().isNotEmpty) {
      await t.pump(const Duration(seconds: 1)); // let the page or dialog finish sliding in, or taps miss
      return;
    }
  }
  throw TestFailure('Timed out waiting for $f');
}

Future<void> addStop(WidgetTester t, String query) async {
  await t.enterText(find.byType(TextField).first, query);
  await t.testTextInput.receiveAction(TextInputAction.search);
  await pumpUntil(t, find.byKey(const ValueKey('search-result-0')));
  await t.tap(find.byKey(const ValueKey('search-result-0')));
  await t.pump(const Duration(seconds: 1));
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('sign up, plan and optimise a route, delete the account', (t) async {
    final email = 'e2e-${Random().nextInt(1 << 32).toRadixString(16)}@example.com';
    const password = 'password123';

    app.main();
    await pumpUntil(t, find.text('Create an account'));

    // Sign up (Nepal).
    await t.tap(find.text('Create an account'));
    await pumpUntil(t, find.widgetWithText(TextField, 'Your name'));
    await t.enterText(find.widgetWithText(TextField, 'Your name'), 'E2E driver');
    // The sign-in screen stays mounted underneath with the same fields: use the top ones.
    await t.enterText(find.widgetWithText(TextField, 'E-mail').last, email);
    await t.enterText(find.widgetWithText(TextField, 'Password').last, password);
    await t.tap(find.text('Nepal'));
    await t.tap(find.widgetWithText(FilledButton, 'Create account'));
    await pumpUntil(t, find.byTooltip('Routes'));

    // The map opens first; new routes are made in the side menu.
    await t.tap(find.byTooltip('Routes'));
    await pumpUntil(t, find.text('New route'));
    await t.tap(find.text('New route'));
    await pumpUntil(t, find.widgetWithText(TextField, 'Name'));
    await t.enterText(find.widgetWithText(TextField, 'Name'), 'E2E Kathmandu');
    await t.tap(find.text('Save'));
    await pumpUntil(t, find.text('E2E Kathmandu'));

    // Three stops found through address search (the server's Nepal index).
    await t.tap(find.text('Type address'));
    await pumpUntil(t, find.text('Or type an address'));
    for (final q in ['Thamel', 'Patan Durbar Square', 'Boudhanath']) {
      await addStop(t, q);
    }
    await t.tap(find.text('Done'));
    await pumpUntil(t, find.text('Optimise'));

    // Optimise with real road times, then the order is marked optimised.
    await t.tap(find.text('Optimise'));
    await pumpUntil(t, find.text('Optimised'), timeout: const Duration(seconds: 60));

    // Delete the account from Settings.
    await t.tap(find.byTooltip('Routes'));
    await pumpUntil(t, find.text('Settings'));
    await t.tap(find.text('Settings'));
    await pumpUntil(t, find.text('Delete account'));
    await t.scrollUntilVisible(find.text('Delete account'), 200);
    await pumpUntil(t, find.text('Delete account').hitTestable()); // a passing message can cover it
    await t.tap(find.text('Delete account'));
    await pumpUntil(t, find.text('Delete for good'));
    await t.enterText(find.widgetWithText(TextField, 'Your password'), password);
    await t.tap(find.text('Delete for good'));
    await pumpUntil(t, find.text('Create an account'));
  });
}
