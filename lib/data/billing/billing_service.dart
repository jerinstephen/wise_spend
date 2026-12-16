import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class StoreProductSummary {
  const StoreProductSummary({
    required this.id,
    required this.title,
    required this.priceLabel,
  });

  final String id;
  final String title;
  final String priceLabel;
}

class BillingActionResult {
  const BillingActionResult({
    required this.succeeded,
    required this.message,
  });

  final bool succeeded;
  final String message;
}

/// Optional store entitlement service backed by `in_app_purchase`.
/// Existing records and basic corrections remain accessible regardless of status.
class BillingService {
  BillingService({InAppPurchase? client}) : _iap = client;

  static const Set<String> proProductIds = {
    'sms_workbench_pro_monthly',
    'sms_workbench_pro_yearly',
  };

  final InAppPurchase? _iap;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  InAppPurchase? get _client {
    if (_iap != null) return _iap;
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return null;
    try {
      return InAppPurchase.instance;
    } catch (_) {
      return null;
    }
  }

  void listenPurchaseUpdates({
    required Future<void> Function(bool active) onEntitlementChanged,
  }) {
    final client = _client;
    if (client == null) return;
    _subscription?.cancel();
    _subscription = client.purchaseStream.listen((purchases) async {
      for (final p in purchases) {
        if (p.status == PurchaseStatus.purchased ||
            p.status == PurchaseStatus.restored) {
          await onEntitlementChanged(true);
          if (p.pendingCompletePurchase) {
            await client.completePurchase(p);
          }
        }
      }
    }, onError: (_) {});
  }

  Future<List<StoreProductSummary>> loadProducts() async {
    final client = _client;
    if (client == null) return const [];
    try {
      final available = await client.isAvailable();
      if (!available) return const [];
      final resp = await client.queryProductDetails(proProductIds);
      return resp.productDetails
          .map(
            (d) => StoreProductSummary(
              id: d.id,
              title: d.title,
              priceLabel: d.price,
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<BillingActionResult> purchaseOrVerify({String? productId}) async {
    final client = _client;
    if (client == null) {
      return const BillingActionResult(
        succeeded: false,
        message: 'Store Billing Unavailable On This Platform',
      );
    }
    try {
      final available = await client.isAvailable();
      if (!available) {
        return const BillingActionResult(
          succeeded: false,
          message: 'Store Billing Service Unavailable',
        );
      }
      final resp = await client.queryProductDetails(proProductIds);
      if (resp.productDetails.isEmpty) {
        return const BillingActionResult(
          succeeded: false,
          message: 'No Store Products Configured For This Build',
        );
      }
      final target = productId != null
          ? resp.productDetails.firstWhere(
              (p) => p.id == productId,
              orElse: () => resp.productDetails.first,
            )
          : resp.productDetails.first;
      final started = await client.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: target),
      );
      return BillingActionResult(
        succeeded: started,
        message: started
            ? 'Store Purchase Flow Started'
            : 'Unable To Start Store Purchase Flow',
      );
    } catch (_) {
      return const BillingActionResult(
        succeeded: false,
        message: 'Store Verification Unavailable Offline',
      );
    }
  }

  Future<BillingActionResult> restorePurchases() async {
    final client = _client;
    if (client == null) {
      return const BillingActionResult(
        succeeded: false,
        message: 'Store Restore Unavailable On This Platform',
      );
    }
    try {
      final available = await client.isAvailable();
      if (!available) {
        return const BillingActionResult(
          succeeded: false,
          message: 'Store Billing Service Unavailable',
        );
      }
      await client.restorePurchases();
      return const BillingActionResult(
        succeeded: true,
        message: 'Store Restore Requested',
      );
    } catch (_) {
      return const BillingActionResult(
        succeeded: false,
        message: 'Store Restore Failed',
      );
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
