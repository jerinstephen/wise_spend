import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/security/backup_service.dart';
import '../../domain/parsers/sms_transaction_parser.dart';
import '../../providers/workbench_providers.dart';
import '../shared/workbench_widgets.dart';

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
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Import CSV Or XML File'),
            subtitle: const Text(
              'Import Supported Bank CSV Or SMS Backup XML Exports',
            ),
            onTap: () => _importCsvOrXml(context, ref),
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
              'Masks Figures In App Views, Semantics, And Widget Payloads',
            ),
            value: prefs?.amountsHidden ?? false,
            onChanged: (val) async {
              await ref
                  .read(preferencesProvider.notifier)
                  .toggleAmountsHidden(val);
              if (context.mounted) {
                WorkbenchFeedback.show(
                  context,
                  val ? 'Amounts Hidden' : 'Amounts Visible',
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
                    val ? 'Biometric Unlock Enabled' : 'Biometric Unlock Disabled',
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
            trailing: TextButton(
              onPressed: () async {
                final next = !(prefs?.proEntitlementActive ?? false);
                await ref
                    .read(preferencesProvider.notifier)
                    .setProEntitlement(next);
                if (context.mounted) {
                  WorkbenchFeedback.show(
                    context,
                    next
                        ? 'Entitlement Activated (Local Verification)'
                        : 'Returned To Standard Access (Records Preserved)',
                  );
                }
              },
              child: Text(
                prefs?.proEntitlementActive == true ? 'Deactivate' : 'Verify',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _syncSmsInbox(BuildContext context, WidgetRef ref) async {
    try {
      final rawMessages = await fetchNativeSmsInbox();
      final store = ref.read(workbenchStoreProvider);
      final accounts = await store.getAccounts();
      final parsed = rawMessages.asMap().entries.map((entry) {
        final msg = entry.value;
        final millis = (msg['date'] as num?)?.toInt() ??
            DateTime.now().millisecondsSinceEpoch;
        return SmsTransactionParser.parseSms(
          id: 'inbox_${entry.key}_$millis',
          sender: (msg['address'] ?? 'BANK').toString(),
          body: (msg['body'] ?? '').toString(),
          receivedAt: DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
          knownAccounts: accounts,
        );
      }).toList(growable: false);

      final count = await store.ingestParsedResults(parsed);
      await ref.read(ledgerSnapshotProvider.notifier).refresh();
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          'SMS Sync Complete ($count New Transactions)',
        );
      }
    } catch (_) {
      if (context.mounted) {
        WorkbenchFeedback.show(
          context,
          'SMS Sync Requires Authorized Permission On Android',
          isError: true,
        );
      }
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
