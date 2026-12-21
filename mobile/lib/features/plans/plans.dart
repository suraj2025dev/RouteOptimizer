import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../widgets/common.dart';

/// Google Play product ids (subscriptions). Each has a 14-day free-trial offer set up in Play Console.
const liteProduct = 'lite_monthly';
const standardProduct = 'standard_monthly';

class PlanStatus {
  const PlanStatus({required this.plan, this.expiresAt, this.inTrial = false, this.stopsPerRoute, this.devices = 1, this.canTransfer = false, this.accountTag});
  final String plan;
  final DateTime? expiresAt;
  final bool inTrial;
  /// Null: no limit.
  final int? stopsPerRoute;
  final int devices;
  final bool canTransfer;
  final String? accountTag;

  static const free = PlanStatus(plan: 'free', stopsPerRoute: 10);

  factory PlanStatus.fromJson(Map<String, dynamic> j) {
    final s = j['status'] as Map<String, dynamic>? ?? j;
    return PlanStatus(
      plan: s['plan'] as String,
      expiresAt: s['expiresAt'] == null ? null : DateTime.parse(s['expiresAt'] as String),
      inTrial: s['inTrial'] == true,
      stopsPerRoute: s['stopsPerRoute'] as int?,
      devices: (s['devices'] as int?) ?? 1,
      canTransfer: s['canTransfer'] == true,
      accountTag: j['accountTag'] as String?,
    );
  }

  String get label => switch (plan) { 'standard' => 'Standard', 'lite' => 'Lite', _ => 'Free' };
  bool get isPaid => plan != 'free';
}

/// The plan from the server; the last answer is kept for offline use.
class PlanNotifier extends AsyncNotifier<PlanStatus> {
  @override
  Future<PlanStatus> build() async {
    if (ref.watch(sessionProvider) == null) return PlanStatus.free;
    final db = ref.read(databaseProvider);
    try {
      final j = await ref.read(apiProvider).get('/v1/billing/status') as Map<String, dynamic>;
      await db.setKv('plan', jsonEncode(j));
      return PlanStatus.fromJson(j);
    } catch (_) {
      final cached = await db.getKv('plan');
      return cached == null ? PlanStatus.free : PlanStatus.fromJson(jsonDecode(cached) as Map<String, dynamic>);
    }
  }

  void set(Map<String, dynamic> status) {
    final old = state.value;
    state = AsyncData(PlanStatus.fromJson({'status': status, 'accountTag': old?.accountTag}));
    unawaited(ref.read(databaseProvider).setKv('plan', jsonEncode({'status': status, 'accountTag': old?.accountTag})));
  }
}

final planProvider = AsyncNotifierProvider<PlanNotifier, PlanStatus>(PlanNotifier.new);

/// Checks the free plan's stops-per-route limit before adding [adding] stops to a route that has [current].
/// Shows the plans when over. Returns true when there is room.
Future<bool> ensureRoom(BuildContext context, WidgetRef ref, {required int current, int adding = 1}) async {
  final plan = ref.read(planProvider).value ?? PlanStatus.free;
  final limit = plan.stopsPerRoute;
  if (limit == null || current + adding <= limit) return true;
  if (!context.mounted) return false;
  final go = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Free plan limit'),
      content: Text('The free plan allows $limit stops per route. Lite and Standard have no limit, and both start with a 14-day free trial.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Not now')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('See plans')),
      ],
    ),
  );
  if (go == true && context.mounted) await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlansScreen()));
  return false;
}

final purchaseServiceProvider = Provider((ref) {
  final s = PurchaseService(ref);
  ref.onDispose(s.dispose);
  return s;
});

/// Google Play Billing. Every purchase is checked by the server with Google before a plan unlocks.
class PurchaseService {
  PurchaseService(this.ref);
  final Ref ref;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  final _iap = InAppPurchase.instance;

  /// Starts listening for purchases (including ones finished while the app was closed). Call once after sign-in.
  void start() {
    _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) {});
  }

  void dispose() => _sub?.cancel();

  Future<List<ProductDetails>> products() async {
    if (!await _iap.isAvailable()) return const [];
    final r = await _iap.queryProductDetails({liteProduct, standardProduct});
    return r.productDetails;
  }

  Future<void> buy(ProductDetails p) async {
    start();
    final tag = ref.read(planProvider).value?.accountTag;
    // applicationUserName becomes Google's obfuscatedAccountId, so the server can tie the purchase to this account.
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: p, applicationUserName: tag));
  }

  Future<void> restore() async {
    start();
    await _iap.restorePurchases();
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
        try {
          final status = await ref.read(apiProvider).post('/v1/billing/google', body: {
            'productId': p.productID,
            'purchaseToken': p.verificationData.serverVerificationData,
          }) as Map<String, dynamic>;
          ref.read(planProvider.notifier).set(status);
        } catch (_) {
          // Not confirmed yet (no signal); Google re-delivers the purchase on the next start.
          continue;
        }
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }
}

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  List<ProductDetails>? _products;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(purchaseServiceProvider).start();
    ref.read(purchaseServiceProvider).products().then((p) {
      if (mounted) setState(() => _products = p);
    }).catchError((Object e) {
      if (mounted) setState(() => _error = 'Google Play is not available on this phone.');
    });
  }

  ProductDetails? _p(String id) => _products?.where((p) => p.id == id).firstOrNull;

  Widget _card(String title, String id, List<String> points, PlanStatus current) {
    final p = _p(id);
    final mine = current.plan == title.toLowerCase();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            if (p != null) Text('${p.price} / month', style: Theme.of(context).textTheme.titleMedium),
          ]),
          for (final t in points) Row(children: [const Icon(Icons.check, size: 18), const SizedBox(width: 6), Expanded(child: Text(t))]),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: mine
                ? const OutlinedButton(onPressed: null, child: Text('Your plan'))
                : FilledButton(
                    onPressed: p == null ? null : () => runGuarded(context, () => ref.read(purchaseServiceProvider).buy(p)),
                    child: const Text('Start 14-day free trial'),
                  ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = ref.watch(planProvider).value ?? PlanStatus.free;
    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(
          'You are on ${plan.label}${plan.inTrial ? ' (free trial)' : ''}'
          '${plan.expiresAt != null ? ', renews or ends ${plan.expiresAt!.toLocal().toString().substring(0, 10)}' : ''}.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text('Free: every feature, up to 10 stops per route, on one phone.'),
        const SizedBox(height: 12),
        if (_products == null && _error == null) const LinearProgressIndicator(),
        if (_error != null) Text(_error!),
        _card('Lite', liteProduct, const ['Unlimited stops per route', 'Every planning and delivery feature', 'One phone'], plan),
        _card('Standard', standardProduct, const ['Everything in Lite', 'Send stops to other drivers (QR code or link)', 'Up to 3 phones at once'], plan),
        TextButton(onPressed: () => runGuarded(context, () => ref.read(purchaseServiceProvider).restore()), child: const Text('Restore purchases')),
        const Text('Subscriptions renew monthly through Google Play until cancelled. Cancel any time in Google Play > Payments & subscriptions.',
            style: TextStyle(fontSize: 12)),
      ]),
    );
  }
}
