import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/money.dart';
import '../../data/notifications/bill_reminder_service.dart';
import '../../data/security/backup_service.dart';
import '../../domain/models/financial_models.dart';
import '../../domain/parsers/sms_transaction_parser.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';
import '../widget_bridge/money_widget_bridge.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(preferencesProvider);
    final capsAsync = ref.watch(flavorCapabilitiesProvider);
    final prefs = prefsAsync.asData?.value;
    final caps = capsAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (caps != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.verified_outlined),
                title: Text(caps.editionSummary),
                subtitle: Text(
                  caps.supportsPhoneSms
                      ? 'Authorized Phone SMS Sync, Imports & Backups Enabled'
                      : 'Manual Entries, Supported XML/CSV Imports & Backups Enabled',
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Data & Imports',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (caps?.supportsPhoneSms ?? false)
            ListTile(
              leading: const Icon(Icons.sms_outlined),
              title: const Text('Sync Phone SMS Inbox'),
              subtitle: Text(
                caps?.supportsBroaderInbox == true
                    ? 'Sideload Inbox & Optional Contacts/Location Tools'
                    : 'Finance-Only SMS Query',
              ),
              onTap: () => _syncSmsInbox(context, ref),
            ),
          if (caps?.supportsContacts ?? false)
            SwitchListTile(
              title: const Text('Optional Contacts Lookup (Sideload)'),
              subtitle: const Text(
                'Resolve Participant Names Locally; Denial Keeps Manual Entry Available',
              ),
              value: prefs?.contactsOptIn ?? false,
              onChanged: (val) async {
                await ref
                    .read(preferencesProvider.notifier)
                    .setContactsOptIn(val);
                if (context.mounted) {
                  WorkbenchFeedback.show(
                    context,
                    val ? 'Contacts Access Enabled' : 'Contacts Access Disabled',
                  );
                }
              },
            ),
          if (caps?.supportsExpenseLocation ?? false)
            SwitchListTile(
              title: const Text('Optional Expense Location (Sideload)'),
              subtitle: const Text(
                'Tag Location Locally On Manual Expenses Only When Enabled',
              ),
              value: prefs?.expenseLocationOptIn ?? false,
              onChanged: (val) async {
                await ref
                    .read(preferencesProvider.notifier)
                    .setExpenseLocationOptIn(val);
                if (context.mounted) {
                  WorkbenchFeedback.show(
                    context,
                    val
                        ? 'Expense Location Enabled'
                        : 'Expense Location Disabled',
                  );
                }
              },
            ),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Import CSV Or XML File'),
            subtitle: const Text(
              'Import Supported Bank CSV Or SMS Backup XML Exports',
            ),
            onTap: () => _importCsvOrXml(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('Vendors & Recurring Directory'),
            subtitle: const Text(
              'Offline Vendor Rules, Subscriptions & Monthly EMIs',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/accounts/vendors'),
          ),
          SwitchListTile(
            title: const Text('Bill & EMI Notifications'),
            subtitle: const Text(
              'Local Reminders For Upcoming EMIs, Bills & AutoPay',
            ),
            value: prefs?.notificationsEnabled ?? true,
            onChanged: (val) async {
              if (val) {
                await BillReminderService.requestPermission();
              }
              await ref
                  .read(preferencesProvider.notifier)
                  .setNotificationsEnabled(val);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  val
                      ? 'Bill & EMI Notifications Enabled'
                      : 'Bill & EMI Notifications Disabled',
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Send Test Bill Reminder'),
            subtitle: const Text(
              'Check Android Notification Permission & Channel',
            ),
            onTap: () async {
              final ok = await BillReminderService.sendTestReminder();
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  ok
                      ? 'Test Bill Notification Sent'
                      : 'Enable Notification Permission To Send Alerts',
                  isError: !ok,
                );
              }
            },
          ),
          const Divider(),
          Text(
            'Encrypted SWB Backups',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.lock_reset_outlined),
            title: const Text('Export Passphrase-Protected SWB Backup'),
            subtitle: const Text('AES-256-GCM With PBKDF2 Key Derivation'),
            onTap: () => _exportBackup(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.restore_page_outlined),
            title: const Text('Restore SWB Backup'),
            subtitle: const Text(
              'Verifies Passphrase Before Updating Local Database',
            ),
            onTap: () => _restoreBackup(context, ref),
          ),
          const Divider(),
          Text(
            'Security & Privacy',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SwitchListTile(
            title: const Text('Hide Amounts Across Screens'),
            subtitle: const Text(
              'Masks Balances And Card Details Across App Screens',
            ),
            value: prefs?.amountsHidden ?? false,
            onChanged: (val) async {
              await ref
                  .read(preferencesProvider.notifier)
                  .toggleAmountsHidden(val);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  val ? 'Balances Hidden' : 'Balances Visible',
                );
              }
            },
          ),
          SwitchListTile(
            title: const Text('Hide Amounts In Widgets'),
            subtitle: const Text(
              'Masks Balances, Card Spend, And Outstanding On Home Widgets',
            ),
            value: prefs?.widgetAmountsHidden ?? false,
            onChanged: (val) async {
              await ref
                  .read(preferencesProvider.notifier)
                  .toggleWidgetAmountsHidden(val);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  val
                      ? 'Home Widget Amounts Hidden'
                      : 'Home Widget Amounts Visible',
                );
              }
            },
          ),
          SwitchListTile(
            title: const Text('PIN App Lock'),
            subtitle: const Text(
              'Gates App Access And Masks Money Widget Payloads',
            ),
            value: prefs?.pinEnabled ?? false,
            onChanged: (val) => _togglePin(context, ref, val),
          ),
          if (prefs?.pinEnabled == true)
            SwitchListTile(
              title: const Text('Biometric Unlock'),
              value: prefs?.biometricEnabled ?? false,
              onChanged: (val) async {
                await ref
                    .read(preferencesProvider.notifier)
                    .setBiometricEnabled(val);
                if (context.mounted) {
                  WorkbenchFeedback.show(
                    context,
                    val
                        ? 'Biometric Unlock Enabled'
                        : 'Biometric Unlock Disabled',
                  );
                }
              },
            ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('Vendors & Recurring Directory'),
            subtitle: const Text(
              'Offline Vendor Rules, Subscriptions & Monthly EMIs',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/accounts/vendors'),
          ),
          const Divider(),
          Text(
            'Notifications & Alerts',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notification Alerts & Feed'),
            subtitle: const Text(
              'View Live Spend, OTP, Limit, Bill, Income & Summary Cards',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/alerts'),
          ),
          SwitchListTile(
            title: const Text('Enable Local Notifications'),
            subtitle: const Text(
              'Styled Android Shade Alerts For Spends, OTPs, Bills & Limits',
            ),
            value: prefs?.notificationsEnabled ?? true,
            onChanged: (val) async {
              if (val) {
                await BillReminderService.requestPermission();
              }
              await ref
                  .read(preferencesProvider.notifier)
                  .setNotificationsEnabled(val);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  val
                      ? 'Local Notifications Enabled'
                      : 'Local Notifications Disabled',
                );
              }
            },
          ),
          if (prefs?.notificationsEnabled ?? true) ...[
            for (final ch in const [
              ('spendAlertsEnabled', 'Spend Alerts'),
              ('otpAlertsEnabled', 'One-Time Codes'),
              ('limitAlertsEnabled', 'Limits'),
              ('billAlertsEnabled', 'Bills'),
              ('incomeAlertsEnabled', 'Income'),
              ('dailySummaryEnabled', 'Daily Summary'),
            ])
              SwitchListTile(
                dense: true,
                title: Text(ch.$2),
                value: switch (ch.$1) {
                  'spendAlertsEnabled' => prefs?.spendAlertsEnabled ?? true,
                  'otpAlertsEnabled' => prefs?.otpAlertsEnabled ?? true,
                  'limitAlertsEnabled' => prefs?.limitAlertsEnabled ?? true,
                  'billAlertsEnabled' => prefs?.billAlertsEnabled ?? true,
                  'incomeAlertsEnabled' => prefs?.incomeAlertsEnabled ?? true,
                  _ => prefs?.dailySummaryEnabled ?? true,
                },
                onChanged: (val) async {
                  await ref
                      .read(preferencesProvider.notifier)
                      .setAlertChannelEnabled(ch.$1, val);
                  if (context.mounted) {
                    WorkbenchFeedback.show(
                      context,
                      val ? '${ch.$2} Enabled' : '${ch.$2} Muted',
                    );
                  }
                },
              ),
          ],
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Send Sample Alert Set'),
            subtitle: const Text(
              'Preview All 6 Styled Cards In Android Notification Shade',
            ),
            onTap: () async {
              final count =
                  await BillReminderService.sendSampleAlertShowcase();
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  count > 0
                      ? 'Sent $count Styled Alerts To Android Shade'
                      : 'Enable Notification Permission To Send Alerts',
                  isError: count == 0,
                );
              }
            },
          ),
          const Divider(),
          Text(
            'Appearance & Money Widget',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: prefs?.themeName ?? 'system',
            decoration: const InputDecoration(
              labelText: 'Theme',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'system', child: Text('System Default')),
              DropdownMenuItem(value: 'light', child: Text('Light Theme')),
              DropdownMenuItem(value: 'dark', child: Text('Dark Theme')),
              DropdownMenuItem(value: 'amoled', child: Text('AMOLED Black')),
            ],
            onChanged: (value) async {
              if (value == null) return;
              await ref.read(preferencesProvider.notifier).setThemeName(value);
              if (context.mounted) {
                WorkbenchFeedback.show(context, 'Theme Updated');
              }
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.tune_outlined),
            title: const Text('Configure Money Widget Defaults'),
            subtitle: const Text(
              'Card Scope, Monthly Limit, Statement Day & Low-Balance Alert',
            ),
            onTap: () => _configureWidgetPlacementDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.widgets_outlined),
            title: const Text('Refresh Money Widget Now'),
            subtitle: const Text('Push Latest Snapshot To Home Screen'),
            onTap: () async {
              await ref.read(ledgerSnapshotProvider.notifier).refresh();
              if (context.mounted) {
                WorkbenchFeedback.show(context, 'Money Widget Snapshot Updated');
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('Vendors & Recurring Directory'),
            subtitle: const Text(
              'Offline Vendor Rules, Subscriptions & Monthly EMIs',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/accounts/vendors'),
          ),
          SwitchListTile(
            title: const Text('Bill & EMI Notifications'),
            subtitle: const Text(
              'Local Reminders For Upcoming EMIs, Bills & AutoPay',
            ),
            value: prefs?.notificationsEnabled ?? true,
            onChanged: (val) async {
              if (val) {
                await BillReminderService.requestPermission();
              }
              await ref
                  .read(preferencesProvider.notifier)
                  .setNotificationsEnabled(val);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  val
                      ? 'Bill & EMI Notifications Enabled'
                      : 'Bill & EMI Notifications Disabled',
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Send Test Bill Reminder'),
            subtitle: const Text(
              'Check Android Notification Permission & Channel',
            ),
            onTap: () async {
              final ok = await BillReminderService.sendTestReminder();
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  ok
                      ? 'Test Bill Notification Sent'
                      : 'Enable Notification Permission To Send Alerts',
                  isError: !ok,
                );
              }
            },
          ),
          const Divider(),
          Text(
            'Optional Services',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(
              caps?.supportsSideloadSupport == true
                  ? 'Sideload Supporter Status'
                  : 'Premium Review Tools (Store Entitlement)',
            ),
            subtitle: Text(
              prefs?.proEntitlementActive == true
                  ? 'Active — Existing Records & Basic Corrections Always Stay Free'
                  : 'Standard Access — Core Ledger & Basic Corrections Always Available',
            ),
            trailing: caps?.supportsSideloadSupport == true
                ? TextButton(
                    onPressed: () async {
                      final next = !(prefs?.proEntitlementActive ?? false);
                      await ref
                          .read(preferencesProvider.notifier)
                          .setProEntitlement(next);
                      if (context.mounted) {
                        WorkbenchFeedback.show(
                          context,
                          next
                              ? 'Sideload Supporter Badge Enabled'
                              : 'Returned To Standard Access',
                        );
                      }
                    },
                    child: Text(
                      prefs?.proEntitlementActive == true
                          ? 'Deactivate'
                          : 'Enable',
                    ),
                  )
                : Wrap(
                    spacing: 4,
                    children: [
                      TextButton(
                        onPressed: () => _verifyStoreBilling(context, ref),
                        child: const Text('Upgrade'),
                      ),
                      TextButton(
                        onPressed: () => _restoreStoreBilling(context, ref),
                        child: const Text('Restore'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _verifyStoreBilling(BuildContext context, WidgetRef ref) async {
    final billing = ref.read(billingServiceProvider);
    billing.listenPurchaseUpdates(
      onEntitlementChanged: (active) =>
          ref.read(preferencesProvider.notifier).setProEntitlement(active),
    );
    final result = await billing.purchaseOrVerify();
    if (context.mounted) {
      WorkbenchFeedback.show(
        context,
        result.message,
        isError: !result.succeeded,
      );
    }
  }

  Future<void> _restoreStoreBilling(BuildContext context, WidgetRef ref) async {
    final billing = ref.read(billingServiceProvider);
    billing.listenPurchaseUpdates(
      onEntitlementChanged: (active) =>
          ref.read(preferencesProvider.notifier).setProEntitlement(active),
    );
    final result = await billing.restorePurchases();
    if (context.mounted) {
      WorkbenchFeedback.show(
        context,
        result.message,
        isError: !result.succeeded,
      );
    }
  }

  Future<void> _configureWidgetPlacementDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final store = ref.read(workbenchStoreProvider);
    final accounts = await store.getAccounts();
    final cards = accounts
        .where((a) => a.kind == AccountKind.creditCard)
        .toList(growable: false);
    final placements = await store.getWidgetPlacements();
    final current = placements.isNotEmpty ? placements.first : null;

    var selectedCardId = current?.cardAccountId;
    final limitCtrl = TextEditingController(
      text: current?.monthlyLimitPaise != null
          ? (current!.monthlyLimitPaise! / 100).toStringAsFixed(0)
          : '',
    );
    final dayCtrl = TextEditingController(
      text: current?.statementDayOverride?.toString() ?? '',
    );
    final lowBalCtrl = TextEditingController(
      text: ((current?.lowBalanceThresholdPaise ??
                  WidgetStateLoader.defaultLowBalanceThresholdPaise) /
              100)
          .toStringAsFixed(0),
    );

    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Configure Money Widget'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String?>(
                  initialValue: selectedCardId,
                  decoration: const InputDecoration(
                    labelText: 'Card Selection',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Cards (Calendar Month)'),
                    ),
                    ...cards.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text('${c.name} (••${c.last4})'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => selectedCardId = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: limitCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monthly Spending Limit (₹)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dayCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Statement Day Override (1–31, Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: lowBalCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Low Balance Threshold (₹, 0 Disables)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save Widget Config'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;

    final limitPaise = limitCtrl.text.trim().isNotEmpty
        ? MoneyFormat.parseRupeesToPaise(limitCtrl.text)
        : null;
    final dayOverride = dayCtrl.text.trim().isNotEmpty
        ? int.tryParse(dayCtrl.text.trim())?.clamp(1, 31)
        : null;
    final lowBalPaise = lowBalCtrl.text.trim().isNotEmpty
        ? (MoneyFormat.parseRupeesToPaise(lowBalCtrl.text) ?? 0)
        : 0;

    await store.saveWidgetPlacement(
      widgetId: current?.widgetId ?? 0,
      ownerToken: current?.ownerToken ?? 'default',
      cardAccountId: selectedCardId,
      monthlyLimitPaise: limitPaise,
      statementDayOverride: dayOverride,
      lowBalanceThresholdPaise: lowBalPaise < 0 ? 0 : lowBalPaise,
    );
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'Money Widget Settings Saved');
    }
  }

  Future<void> _syncSmsInbox(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(smsSyncControllerProvider.notifier)
        .ensurePermissionAndSync(forceRequestIfDenied: true);
    if (context.mounted && result.statusMessage != null) {
      WorkbenchFeedback.show(
        context,
        result.statusMessage!,
        isError: result.permissionStatus == SmsPermissionStatus.denied,
      );
    }
  }

  Future<void> _importCsvOrXml(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xml'],
      );
      if (picked.isEmpty || picked.single.path == null) return;
      final file = File(picked.single.path!);
      final content = await file.readAsString();
      final store = ref.read(workbenchStoreProvider);
      final accounts = await store.getAccounts();

      final ext = p.extension(file.path).toLowerCase();
      final results = ext == '.xml'
          ? SmsTransactionParser.parseXml(
              xmlText: content,
              knownAccounts: accounts,
            )
          : SmsTransactionParser.parseCsv(
              csvText: content,
              knownAccounts: accounts,
            );
      final count = await store.ingestParsedResults(results);
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          'Imported $count Transactions From ${ext.toUpperCase()}',
        );
      }
    } catch (_) {
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          'Could Not Parse Selected Import File',
          isError: true,
        );
      }
    }
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final passphrase = await _promptPassphrase(
      context,
      title: 'Export Encrypted SWB Backup',
      confirmLabel: 'Export Backup',
    );
    if (passphrase == null || !context.mounted) return;
    try {
      final encrypted = await ref
          .read(backupServiceProvider)
          .exportEncryptedBackup(
            db: ref.read(databaseProvider),
            passphrase: passphrase,
          );
      final tempDir = await getTemporaryDirectory();
      final file = File(p.join(tempDir.path, 'sms_workbench_backup.swb'));
      await file.writeAsString(encrypted);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'SMS Workbench Backup'),
      );
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Encrypted SWB Backup Ready');
      }
    } catch (_) {
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          'Failed To Export Encrypted Backup (Use At Least 6 Characters)',
          isError: true,
        );
      }
    }
  }

  Future<void> _restoreBackup(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.pickFiles(type: FileType.any);
      if (picked.isEmpty || picked.single.path == null || !context.mounted) {
        return;
      }
      final passphrase = await _promptPassphrase(
        context,
        title: 'Enter Backup Passphrase',
        confirmLabel: 'Restore Backup',
      );
      if (passphrase == null || !context.mounted) return;

      final content = await File(picked.single.path!).readAsString();
      await ref.read(backupServiceProvider).restoreEncryptedBackup(
            db: ref.read(databaseProvider),
            encryptedJson: content,
            passphrase: passphrase,
          );
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      ref.invalidate(preferencesProvider);
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'Backup Restored Successfully');
      }
    } on BackupDecryptionException catch (e) {
      if (context.mounted) {
        WorkbenchFeedback.show(context, e.message, isError: true);
      }
    } catch (_) {
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          'Failed To Restore Backup File',
          isError: true,
        );
      }
    }
  }

  Future<String?> _promptPassphrase(
    BuildContext context, {
    required String title,
    required String confirmLabel,
  }) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Passphrase (Min 6 Characters)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    return ctrl.text;
  }

  Future<void> _togglePin(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    if (!enable) {
      await ref.read(securityServiceProvider).clearPin();
      await ref.read(preferencesProvider.notifier).setPinEnabled(false);
      if (context.mounted) {
        WorkbenchFeedback.show(context, 'PIN App Lock Disabled');
      }
      return;
    }

    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set App Lock PIN'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'PIN (At Least 4 Digits)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final pin = ctrl.text.trim();
    if (pin.length < 4) {
      WorkbenchFeedback.show(
        context,
        'PIN Must Be At Least 4 Digits',
        isError: true,
      );
      return;
    }
    await ref.read(securityServiceProvider).setPin(pin);
    await ref.read(preferencesProvider.notifier).setPinEnabled(true);
    if (context.mounted) {
      WorkbenchFeedback.show(context, 'PIN App Lock Enabled');
    }
  }
}
