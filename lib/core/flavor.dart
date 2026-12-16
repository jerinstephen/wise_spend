import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Supported distribution editions matching Spec.md Section 01.
enum AppFlavor {
  sideload('sideload', 'SMS Workbench Sideload'),
  playBankSms('playBankSms', 'SMS Workbench'),
  manual('manual', 'SMS Workbench Manual');

  const AppFlavor(this.id, this.displayName);

  final String id;
  final String displayName;

  static AppFlavor fromId(String? value) {
    return switch (value) {
      'sideload' => AppFlavor.sideload,
      'playBankSms' => AppFlavor.playBankSms,
      'manual' => AppFlavor.manual,
      _ => AppFlavor.manual,
    };
  }
}

/// Runtime capability flags derived from the active flavor and host OS.
@immutable
class FlavorCapabilities {
  const FlavorCapabilities({
    required this.flavor,
    required this.isIos,
  });

  factory FlavorCapabilities.fromEnvironment({
    String? overrideFlavor,
    bool? overrideIsIos,
  }) {
    const envFlavor = String.fromEnvironment('APP_FLAVOR', defaultValue: 'sideload');
    final isIos = overrideIsIos ?? (!kIsWeb && Platform.isIOS);
    final resolvedFlavor = isIos
        ? AppFlavor.manual
        : AppFlavor.fromId(overrideFlavor ?? envFlavor);
    return FlavorCapabilities(flavor: resolvedFlavor, isIos: isIos);
  }

  final AppFlavor flavor;
  final bool isIos;

  /// Only Android sideload and playBankSms can query or listen to phone SMS.
  bool get supportsPhoneSms =>
      !isIos && (flavor == AppFlavor.sideload || flavor == AppFlavor.playBankSms);

  /// Broader inbox management tools are limited to Android sideload.
  bool get supportsBroaderInbox => !isIos && flavor == AppFlavor.sideload;

  /// Contacts access is optional and strictly limited to Android sideload.
  bool get supportsContacts => !isIos && flavor == AppFlavor.sideload;

  /// Expense location tagging is optional and strictly limited to Android sideload.
  bool get supportsExpenseLocation => !isIos && flavor == AppFlavor.sideload;

  /// Store editions use Play Billing / StoreKit; sideload uses separate support.
  bool get supportsStoreBilling =>
      flavor == AppFlavor.playBankSms || flavor == AppFlavor.manual;

  bool get supportsSideloadSupport => flavor == AppFlavor.sideload;

  String get editionSummary => switch (flavor) {
        AppFlavor.sideload => 'Android Sideload Edition',
        AppFlavor.playBankSms => 'Play Bank SMS Edition',
        AppFlavor.manual => isIos ? 'App Store Manual Edition' : 'Play Manual Edition',
      };
}
