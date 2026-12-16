import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../providers/workbench_providers.dart';

class WorkbenchFeedback {
  WorkbenchFeedback._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
        action: (actionLabel != null && onAction != null)
            ? SnackBarAction(
                label: actionLabel,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }
}

class AmountText extends ConsumerWidget {
  const AmountText(
    this.paise, {
    super.key,
    this.style,
    this.useTrueMinusForPositive = false,
    this.showPlusForPositive = false,
    this.unavailableLabel = 'Unavailable',
    this.debtHighlight = false,
  });

  final int? paise;
  final TextStyle? style;
  final bool useTrueMinusForPositive;
  final bool showPlusForPositive;
  final String unavailableLabel;
  final bool debtHighlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final masked = prefs?.amountsHidden ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String text;
    if (masked) {
      text = '••••';
    } else if (paise == null) {
      text = unavailableLabel;
    } else {
      text = MoneyFormat.formatPaise(
        paise!,
        useTrueMinusForPositive: useTrueMinusForPositive,
        showPlusForPositive: showPlusForPositive,
      );
    }

    Color? color = style?.color;
    if (!masked && debtHighlight && paise != null && paise! != 0) {
      color = isDark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E);
    }

    return Semantics(
      label: MoneyFormat.semanticsAmount(paise, masked: masked),
      excludeSemantics: masked,
      child: Text(
        text,
        style: (style ?? const TextStyle()).copyWith(color: color),
      ),
    );
  }
}

class SummaryMetricCard extends StatelessWidget {
  const SummaryMetricCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final Widget child;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 8),
              child,
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class PinLockGate extends ConsumerStatefulWidget {
  const PinLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PinLockGate> createState() => _PinLockGateState();
}

class _PinLockGateState extends ConsumerState<PinLockGate> {
  final _pinController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _verifyPin() async {
    final ok = await ref
        .read(securityServiceProvider)
        .verifyPin(_pinController.text.trim());
    if (!mounted) return;
    if (ok) {
      _pinController.clear();
      setState(() => _errorText = null);
      ref.read(pinUnlockedProvider.notifier).unlock();
      WorkbenchFeedback.show(context, 'Workbench Unlocked');
    } else {
      setState(() => _errorText = 'Incorrect PIN');
      WorkbenchFeedback.show(context, 'Incorrect PIN Entered', isError: true);
    }
  }

  Future<void> _tryBiometric() async {
    final ok =
        await ref.read(securityServiceProvider).authenticateBiometric();
    if (!mounted) return;
    if (ok) {
      ref.read(pinUnlockedProvider.notifier).unlock();
      WorkbenchFeedback.show(context, 'Biometric Unlock Succeeded');
    } else {
      WorkbenchFeedback.show(
        context,
        'Biometric Verification Cancelled Or Unavailable',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final unlocked = ref.watch(pinUnlockedProvider);
    final requiresLock = (prefs?.pinEnabled ?? false) && !unlocked;

    if (!requiresLock) return widget.child;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Unlock SMS Workbench',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Enter PIN',
                      errorText: _errorText,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _verifyPin(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _verifyPin,
                    child: const Text('Unlock'),
                  ),
                  if (prefs?.biometricEnabled ?? false) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _tryBiometric,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Use Biometrics'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
