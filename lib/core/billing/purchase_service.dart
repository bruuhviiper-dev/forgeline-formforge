import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common/app_state.dart';
import 'entitlement.dart';

class PurchaseService extends ChangeNotifier {
  static const productPro      = 'formforge_pro';
  static const productLifetime = 'formforge_pro_lifetime';

  static const _keyVerifiedAt = 'entitlement_verified_at';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  Entitlement _entitlement = const EntitlementFree();
  List<ProductDetails> _products = [];
  bool _loading = false;
  String? _purchaseError;

  Entitlement          get entitlement   => _entitlement;
  List<ProductDetails> get products      => _products;
  bool                 get isPro         => _entitlement is EntitlementPro;
  bool                 get loading       => _loading;
  String?              get purchaseError => _purchaseError;

  ProductDetails? get proPlan =>
      _products.where((p) => p.id == productPro).firstOrNull;
  ProductDetails? get lifetimePlan =>
      _products.where((p) => p.id == productLifetime).firstOrNull;

  Future<void> init(AppState appState) async {
    await _loadCachedEntitlement(appState);
    if (!await _iap.isAvailable()) return;
    _sub = _iap.purchaseStream.listen(
      (purchases) => _handlePurchases(purchases, appState),
      onError: (_) {},
    );
    await _loadProducts();
    _restoreSilent(appState);
  }

  Future<void> _loadCachedEntitlement(AppState appState) async {
    if (!appState.isPro) return;
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_keyVerifiedAt);
    if (raw == null) return;
    final verifiedAt = DateTime.tryParse(raw);
    if (verifiedAt == null) return;
    final cached = EntitlementPro(source: 'cached', verifiedAt: verifiedAt);
    if (cached.isCacheValid) {
      _entitlement = cached;
      notifyListeners();
    } else {
      await appState.grantPro(value: false);
    }
  }

  Future<void> _loadProducts() async {
    _loading = true; notifyListeners();
    try {
      final resp = await _iap.queryProductDetails({productPro, productLifetime});
      _products = resp.productDetails;
      if (resp.error != null) _purchaseError = resp.error!.message;
    } catch (e) {
      _purchaseError = e.toString();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> buyPro() async {
    if (proPlan == null) return;
    _purchaseError = null; notifyListeners();
    await _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: proPlan!),
    );
  }

  Future<void> buyLifetime() async {
    if (lifetimePlan == null) return;
    _purchaseError = null; notifyListeners();
    await _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: lifetimePlan!),
    );
  }

  Future<void> restore(AppState appState) async {
    _purchaseError = null;
    _loading = true; notifyListeners();
    try {
      await _iap.restorePurchases();
    } catch (e) {
      _purchaseError = e.toString();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  void _restoreSilent(AppState appState) {
    _iap.restorePurchases().catchError((_) {});
  }

  void _handlePurchases(List<PurchaseDetails> purchases, AppState appState) {
    for (final p in purchases) {
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _grantPro(p, appState);
        case PurchaseStatus.error:
          _purchaseError = p.error?.message ?? 'Purchase failed';
          notifyListeners();
        case PurchaseStatus.canceled:
          break;
        case PurchaseStatus.pending:
          break;
      }
      if (p.pendingCompletePurchase) _iap.completePurchase(p);
    }
  }

  Future<void> _grantPro(PurchaseDetails p, AppState appState) async {
    final now = DateTime.now();
    _entitlement = EntitlementPro(
      source: p.status == PurchaseStatus.restored ? 'restored' : 'subscription',
      verifiedAt: now,
    );
    await appState.grantPro();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyVerifiedAt, now.toIso8601String());
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
