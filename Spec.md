# SMS Workbench

Product and engineering specification · 16 December 2026

**Baseline** Flutter 0.29.38 (104) · revision `48e2dbe` · Drift schema 12

## 01 / Product and scope

SMS Workbench helps people in India understand spending, reconcile bank and credit-card activity, plan upcoming payments and share expenses. It turns available messages, imports and manual entries into an editable financial history. A user should be able to trace a figure to its source and correct a classification without changing the original SMS.

### Decisions the product supports

| User question | Where to look | What the answer means |
| --- | --- | --- |
| How much did I spend today? | Today, Activity, Money Widget | Today and Activity show personal spending. The widget focuses on card and UPI payments. |
| How much money do I have? | Accounts, Money Widget | Latest supported bank balance observations, adjusted for later movements. |
| What is safe to spend? | Plan, Deductions | Money remaining after eligible commitments, with assumptions visible. |
| What do I owe on a card? | Accounts, Credit Cards | Statement balance, repayments and newer charges are separate figures. |
| Which purchases drove spending? | Insights | Monthly categories and the ten largest individual payments. |
| Who owes me money? | Trips, people splits | Personal shares, other participants’ shares and recorded repayments. |

### Editions, flavors and permissions

| Edition / Flavor | Target platforms & access | Target SDK / OS |
| --- | --- | --- |
| Android Sideload (`sideload`) | Phone SMS (`telephony`), broader inbox tools and imports. Contacts and expense location are optional. | Android API 35 (Min 26) |
| Android Play Bank SMS (`playBankSms`) | Finance-only phone SMS and imports. No contacts or location access. | Android API 36 (Min 26) |
| Play / App Store Manual (`manual`) | Android & iOS. Manual entries, supported XML/CSV imports and backups. No phone SMS, contacts or location access. | Android API 36 / iOS 15.0+ |

All Android editions support Android 8.0 (API 26) and later; iOS supports iOS 15.0 and later (Manual edition only due to platform sandboxing). Play/App Store variants share the configured store bundle/application ID. Sideload uses a separate application ID. Granting phone, notification or location access is a user decision. Denial must leave supported manual workflows accessible.

### Boundaries

The app estimates financial activity from partial records. Bank statements remain authoritative. A reminder, payment plan or forecast does not establish that a payment posted. The app must preserve the distinction between an unknown amount and a confirmed zero.

This document describes the baseline above. Verification targets in section 06 are release criteria, not claims of measured performance. When older notes disagree, check the Gradle/Xcode build configuration, merged manifests/plists, current Dart/native source and executable tests.

## 02 / Screens and workflows

The four primary destinations in the navigation shell (`NavigationBar`) are **Today**, **Activity**, **Plan** and **Insights**. Accounts, card details, trips and settings are supporting routes (`go_router`). Navigation should preserve tab state (`StatefulShellRoute`) and the selected period while avoiding replacing usable content with an empty screen during refresh.

### Daily review

1. Open Today to review saved-data freshness, spending pace, weekly allowance, bank balance and items needing attention.
2. Open Activity to browse payments for a day or month. Use search and filters to locate the underlying entry. Empty results, unavailable data and loading must be distinguishable.
3. Open a payment to review amount, counterparty, account, payment method, effective date and original SMS where available.
4. Correct the category or flow, edit notes and tags, or split an expense. Explain the scope of a remembered payee rule before applying it. Respect explicit choices on other payments. Offer undo (`SnackBarAction`) where supported.
5. After saving, invalidate affected providers, refresh period totals, summaries and the native home-screen widget. Avoid duplicate submissions. On failure, explain what did not save and provide a way to retry.

### Planning and accounts

| Surface | Required behavior |
| --- | --- |
| Plan | Show spending pace, payday planning, category budgets, bills and reminders. Report the period and explain what is reserved. |
| Deductions | Show included obligations, payment matches, estimates, overdue items and uncertain matches. Allow supported corrections. |
| Accounts | Show bank and card summaries from current saved data. Provide history, card activity and repayments when details are ready. Mask all monetary details consistently. |
| Credit Cards | Show statement and due information, unbilled charges, available credit, cycle plan, repayment history and payment scenarios. Label estimated interest and missing settings. |
| Insights | Show monthly spending, category breakdown, trends, review tools and the Top 10 Spends table. Give users a path to inspect underlying payments. |

### Other workflows

* **Trips and splits** support participants, expenses, individual shares, settlements and reports. Keep the full payment and the user's personal share distinguishable.
* **Mindful spending** includes Check Before You Buy, a waiting list, savings goals and recurring-spending review. Waiting-list decisions alone must not create bank movements.
* **Settings** covers data connection, supported imports, backups, PIN/biometrics, amount visibility, alerts, theme and Money Widget. Edition-specific controls must reflect available capabilities at runtime via flavor flags.
* **Optional services** include Google Play Billing / StoreKit entitlement verification for premium review tools. Access to existing records and basic corrections must survive subscription expiry. Sideload support payments are separate from Pro access.

## 03 / Financial definitions

Use integer paise (`int` in Dart, representing `₹1 = 100 paise`) or exact fixed-point decimal arithmetic (`decimal` package) for money—never IEEE 754 `double`. Format rupees using Indian grouping (`en_IN` locale via `intl`) and preserve meaningful paise. Use the effective transaction time in the device time zone (`timezone`). A calendar month starts at local midnight on day one and ends just before the next month's start.

### One transaction, several views

| Figure | Calculation and exclusions |
| --- | --- |
| Personal spending | Sum positive effective amounts classified as SPEND after duplicate handling, personal splits, applicable refund adjustments and active transfer holds. Exclude income, transfers, excluded items and Not Me entries. |
| Bank balance | For each eligible account start with the latest valid reported balance. Apply deduplicated signed movements strictly later than that observation. Combine eligible accounts. Use the manual fallback only when no eligible bank balance is available. |
| After commitments | Combined bank balance less remaining included obligations. A negative result is a shortfall. If bank balance is missing, the result is unavailable. |
| Weekly allowance | Confirmed weekly limit less eligible personal spending from Monday in chosen categories. An empty selection includes all categories. Reset Monday without carryover. |
| Card statement remaining | Use the statement and confirmed matching repayment evidence. Keep later unbilled purchases separate. Do not infer payment from a reminder. |
| Available credit | Use eligible available-credit evidence or the supported statement and limit estimate. Apply subsequent eligible purchases, refunds and repayments once. Keep it separate from bank cash. |

### Worked reconciliation

An account reports ₹20,000 at 09:00. At 10:00 the user pays ₹1,200 by UPI, then spends ₹800 on a credit card. There are no other movements. The estimated bank balance is **₹18,800**. Personal spending is **₹2,000**. The card purchase affects card liability when posted.

If all remaining included commitments, including any applicable card liability, total ₹3,500, the amount after commitments is **₹15,300**. A matched payment already reflected in the balance must never remain reserved in full. A new bank observation replaces the earlier starting point.

### Corrections and uncertainty

Category changes reallocate eligible spend. A transfer between owned accounts may change each account balance while contributing zero personal spending. A card repayment may reduce bank cash and card liability without counting the purchase twice. A ₹1,000 shared meal with a ₹400 personal share can reduce bank cash by ₹1,000 while adding ₹400 to personal spending.

Use pure Dart domain engines—`SpendingLedger`, `BankBalances`, `CardBillingSummary`, `CardAccounts` and `CommitmentEngine`—for their respective calculations so logic runs identically in unit tests, UI isolates, and headless background workers. See [Commitment timing rules](https://www.google.com/search?q=commitment-timing-rules.md) for reconciliation details.

## 04 / Money Widget and large payments

**Money Widget** is the only home-screen provider, implemented via `home_widget` backed by native Android `AppWidgetProvider` (Jetpack Glance or XML RemoteViews) and iOS `WidgetKit` (SwiftUI) reading serialized widget snapshots. On Android, it defaults to 4×3 and supports resizing. Each placement has independent card selection, monthly spending limit, optional statement-day override and low-balance threshold. Retired widget placements may need removal and replacement.

### Display and actions

| Area | Content and behavior |
| --- | --- |
| Header | Today and local day/month, plus the current limit status. |
| Today | Combined credit-card and UPI spending with separate subtotals across all cards. Count card-funded UPI once as card spending. |
| Unbilled Card Spend | Eligible card charges after each card's previous statement close through today. Exclude UPI paid directly from bank accounts. |
| Progress | Show period spend, personal limit and amount left or over. Tap to deep-link into Plan. When no limit exists, offer Set Monthly Limit and open configuration. |
| Bill In | Show Today, Tomorrow or days to the next close. Use the nearest close for multiple cards. Omit salary information and exact bill dates. |
| Bank Balance | Show combined bank balance before commitments. Pulse a dot with Low Balance strictly below ₹6,000 by default. Zero or blank disables the alert. Suppress it for hidden or missing balances. |

Tap the widget body to deep-link into Today (`smsworkbench://today`). Use native launcher configuration (Android configuration Activity / iOS AppIntents) to edit a placement. Keep spending, budget and bank balance visually distinct. Distribute extra height across sections, preserve readable text of at least 12sp/pt and keep interactive targets at least 48dp/pt. Support light, dark and AMOLED themes.

### Periods, colors and boundaries

* **All Cards** measures calendar-month card and UPI spending against the personal limit. **One card** measures that card's statement-cycle spending. Neither setting changes the bank's credit limit or the in-app Cycle Plan.
* A close on the 19th includes that day in the ending cycle. The new cycle begins on the 20th. Clamp days 29–31 to the month's last valid day. Use the configured day, then the app default of 19 when unavailable.
* Below 70% show On Track. From 70% through exactly 100% show Near Limit. Above 100% show Over Limit with a capped bar and overflow mark. Handle no limit and no card explicitly.
* Display nonzero spending with the true minus sign (`−`) and debt red, light `#B3261E` or dark `#FF8A80`. Keep zero, remaining allowance, balance and countdown neutral. The locked state masks amounts and hides revealing status, progress and alerts.

### Insights · Top 10 Spends

Start with the Insights month. Previous and next controls change the table independently. Stop forward navigation at the current month. Show day, payee and personal amount for up to ten individual eligible payments, highest first. Break ties by newer time, then fingerprint ascending. Repeated purchases at the same merchant remain separate. Show a clear empty month or load failure. Ignore late async responses for a month the user has left.

## 05 / Architecture and privacy

The client uses **Flutter (Dart 3.x)** with Material 3 widgets, **Riverpod** for reactive state and dependency injection, **go_router** for declarative navigation, and **Drift** (SQLite) for local persistence. Android targets compile SDK 36 with minimum SDK 26; iOS targets iOS 15.0+.

### Project layout

* `lib/` — Pure Dart financial engines, Drift database schema/DAOs, Riverpod providers, and Flutter UI features (`today`, `activity`, `plan`, `insights`, `accounts`, `trips`, `settings`).
* `android/app/src/{main,sideload,playBankSms,manual}/` — Kotlin/Java platform channels for SMS inbox queries, `BroadcastReceiver` for incoming SMS, WorkManager tasks, and native `AppWidgetProvider`.
* `ios/Runner/` & `ios/MoneyWidget/` — Swift platform channels, file/backup pickers, `BGTaskScheduler`, and WidgetKit extension.

### Data flow

1. **Ingest.** An authorized Android SMS sync (via MethodChannel/EventChannel), file import, restore or manual entry supplies records. Preserve original evidence, identity and deletion history. Avoid duplicating previously imported transactions.
2. **Persist.** `WorkbenchStore` coordinates Drift transactions. Archive records and the daily journal preserve source data and corrections. Parsed transactions and category allocations are rebuildable indexes. Keep Drift schema migrations non-destructive (`MigrationStrategy`).
3. **Resolve.** Parsing, transfer detection, payee rules, overrides and adjustments run in a background Dart `Isolate` (`compute` / worker isolate) to produce the spending ledger. Financial projections derive monthly totals, balances, card accounts and planning inputs.
4. **Read.** Use valid saved summaries for fast startup. Prefer indexed Drift queries for focused views. The largest-payments query limits results to ten. The in-memory fallback must produce the same ordering and values.
5. **Present.** Riverpod `AsyncNotifier`s expose immutable state snapshots built on worker isolates. Widgets render synchronously from prepared state. Cancel or ignore stale async results after navigation, relevant revisions, privacy changes or provider disposal. Retain previous data (`AsyncValue.copyWithPrevious`) during refresh.
6. **Refresh.** Money Widget uses `WidgetUpdater`, `WidgetStateLoader`, `WidgetStateRepository` and native bridge serialization (`home_widget` / SharedPreferences / App Groups). Refresh after data, privacy, configuration and date changes. `workmanager` (Android WorkManager / iOS BGTaskScheduler) schedules periodic and midnight rollover work.

### Responsiveness contract

Payment editing must not scan an SMS inbox or block the Flutter UI isolate. Use prepared transfer suggestions where applicable, resolve missing data in a background isolate, and count matching payees asynchronously. Capture form values in UI state before dispatching background writes. Serialize journal changes. Keep derived data consistent with the saved revision. Avoid full archive reads for purely visual changes.

### Security and data handling

* The PIN/biometric lock (`local_auth` + `flutter_secure_storage`) gates app access. A configured PIN also masks widget amounts in serialized widget payloads. The global amount-visibility preference applies across financial surfaces. Do not reveal hidden figures through progress bars, `Semantics` accessibility labels, notifications or stale widget frames.
* Drift SQLite data resides in app-private storage (Application Support / internal files directory). The PIN does not encrypt the database unless SQLCipher is explicitly enabled. Android `allowBackup` and iOS iCloud backup of the raw database are disabled. Exported SWB backups are passphrase-protected (AES-256-GCM with Argon2id/PBKDF2 key derivation). Users must retain their passphrase independently.
* Use synthetic test messages. Keep SMS bodies, account details, amounts, credentials and tokens out of logs and crash diagnostics. Network-enabled features must document their data flows. Core spending calculations run 100% locally.
* Validate widget placement ownership before saving settings. Keep the Android widget receiver/configuration components properly scoped and check exported components against the manifest contract for every flavor.

## 06 / Acceptance and release checks

Use synthetic data with a fixed clock (`clock` package) and explicit time zone for financial comparisons. Record the tested revision, flavor, device/simulator, OS version and dataset. A successful build alone does not establish correctness or responsiveness.

### Essential scenarios

| ID | Exercise | Expected result |
| --- | --- | --- |
| FIN-01 | Import the same debit twice, then reclassify it as an own-account transfer. | One eligible purchase before correction and zero personal spend afterward. Bank movements remain independently reconciled. |
| FIN-02 | Match a bill payment before and after a balance observation. | Both cases deduct the payment exactly once. Missing bank data stays unavailable. |
| CARD-01 | Test closes on the 19th and 31st, including leap February. | Correct day boundary, countdown and unbilled charges. A repayment does not add spending. |
| EDIT-01 | Change category, flow, note and split. Undo where available. Reopen the app. | Updates persist, totals reconcile, the Flutter UI stays at 60/120 fps and Activity remains populated. |
| INS-01 | Use 13 payments, ties, repeated payees and a prior-year December. Navigate rapidly. | At most ten eligible rows, correct sorting and no stale month. Indexed Drift and in-memory ledger results agree. |
| WID-01 | Spend ₹420 by card and ₹220 by UPI. Test 70%, 100% and above limit. | Today shows −₹640 with the correct split. Thresholds follow section 04. |
| WID-02 | Test ₹5,999.99, ₹6,000, a custom threshold, missing balance and PIN. | Alert only below the enabled threshold with visible, known balance. No amount leakage in widget state or semantics. |
| UX-01 | Resize on a launcher, change theme, increase system text scale factor and restart. | Key amounts remain legible, aligned and accessible. Verify real launcher/home-screen behavior separately. |
| DATA-01 | Upgrade an existing Drift database, export and restore a backup, then try an invalid passphrase. | Records and corrections survive schema migration and valid restore. Invalid input cannot overwrite current data. |

### Performance targets to measure

With 30,000 synthetic SMS, target an Accounts first frame within 150 ms with a saved summary or 300 ms without one (measured in `--profile` mode via Flutter DevTools). Check for UI-isolate frame build/raster times exceeding 16 ms (or 8 ms on 120 Hz displays) while opening and expanding Accounts. Measure edit latency separately from background isolate completion. Compare unchanged and single-edit cases. These targets require real-device profile traces.

### Verification commands

Run from the repository root. Use `gradlew.bat` on Windows for Android-specific checks. Run integration tests only on a dedicated synthetic emulator/simulator.

* `flutter test`
* `flutter build apk --flavor sideload --debug`
* `flutter build apk --flavor playBankSms --debug`
* `flutter build apk --flavor manual --debug`
* `python -m unittest discover -s checks -p "check_*.py" -v`
* `python checks/run_all.py --flutter`
* `flutter test integration_test/app_test.dart --flavor sideload`

See [Money Widget](https://www.google.com/search?q=money-widget.md), [Design specification](design-spec.md), [Security notes](security-notes.md) and [Background work](https://www.google.com/search?q=background-work.md). Review `pubspec.yaml`, `android/app/build.gradle.kts`, `lib/data/database/workbench_database.dart` and `checks/manifest_contract.json` when updating this baseline.