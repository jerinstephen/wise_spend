import WidgetKit
import SwiftUI
import AppIntents

struct MoneyWidgetPayloadModel: Codable {
    let headerDateLabel: String?
    let limitStatus: String?
    let todayDisplay: String?
    let todaySplitDisplay: String?
    let unbilledDisplay: String?
    let periodSpendDisplay: String?
    let limitDisplay: String?
    let remainingDisplay: String?
    let isOverLimit: Bool?
    let progressRatio: Double?
    let billInLabel: String?
    let bankBalanceDisplay: String?
    let lowBalanceAlert: Bool?
    let isMasked: Bool?
    let themeMode: String?
}

struct MoneyWidgetEntry: TimelineEntry {
    let date: Date
    let payload: MoneyWidgetPayloadModel
}

struct ConfigureMoneyWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Money Widget Settings"
    static var description = IntentDescription("Choose card scope and spending limits.")

    @Parameter(title: "Card Scope", default: "All Cards")
    var cardScope: String
}

struct MoneyWidgetProvider: AppIntentTimelineProvider {
    private let appGroupId = "group.com.wisespend.app.moneywidget"

    func placeholder(in context: Context) -> MoneyWidgetEntry {
        MoneyWidgetEntry(
            date: Date(),
            payload: MoneyWidgetPayloadModel(
                headerDateLabel: "Today",
                limitStatus: "On Track",
                todayDisplay: "₹0",
                todaySplitDisplay: "Card ₹0 · UPI ₹0",
                unbilledDisplay: "₹0",
                periodSpendDisplay: "₹0",
                limitDisplay: "₹25,000",
                remainingDisplay: "₹25,000 Left",
                isOverLimit: false,
                progressRatio: 0.0,
                billInLabel: "19 Days",
                bankBalanceDisplay: "Unavailable",
                lowBalanceAlert: false,
                isMasked: false,
                themeMode: "system"
            )
        )
    }

    func snapshot(for configuration: ConfigureMoneyWidgetIntent, in context: Context) async -> MoneyWidgetEntry {
        loadEntry()
    }

    func timeline(for configuration: ConfigureMoneyWidgetIntent, in context: Context) async -> Timeline<MoneyWidgetEntry> {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }

    private func loadEntry() -> MoneyWidgetEntry {
        let defaults = UserDefaults(suiteName: appGroupId)
        if let raw = defaults?.string(forKey: "money_widget_default"),
           let data = raw.data(using: .utf8),
           let decoded = try? JSONDecoder().decode(MoneyWidgetPayloadModel.self, from: data) {
            return MoneyWidgetEntry(date: Date(), payload: decoded)
        }
        return placeholder(in: .init())
    }
}

struct MoneyWidgetEntryView: View {
    var entry: MoneyWidgetEntry
    @Environment(\.colorScheme) var systemScheme

    var body: some View {
        let p = entry.payload
        let masked = p.isMasked ?? false
        let isDark = p.themeMode == "dark" || p.themeMode == "amoled" || (p.themeMode == "system" && systemScheme == .dark)
        let debtRed = isDark ? Color(red: 1.0, green: 0.54, blue: 0.50) : Color(red: 0.70, green: 0.15, blue: 0.12)

        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(p.headerDateLabel ?? "Today")
                    .font(.caption.bold())
                Spacer()
                Text(p.limitStatus ?? "No Limit")
                    .font(.caption.bold())
                    .foregroundColor(p.limitStatus == "Over Limit" ? debtRed : .teal)
            }

            Divider()

            HStack {
                Text("Today Spend")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(p.todayDisplay ?? "₹0")
                    .font(.title3.bold())
                    .foregroundColor(masked ? .primary : debtRed)
            }
            Text(p.todaySplitDisplay ?? "Card ₹0 · UPI ₹0")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("Unbilled Card: \(p.unbilledDisplay ?? "₹0")")
                .font(.caption)
                .foregroundColor(.secondary)

            Link(destination: URL(string: "smsworkbench://plan")!) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("\(p.periodSpendDisplay ?? "₹0") / \(p.limitDisplay ?? "No Limit")")
                            .font(.caption)
                        Spacer()
                        Text(p.remainingDisplay ?? "Set Monthly Limit")
                            .font(.caption.bold())
                    }
                    ProgressView(value: masked ? 0.0 : min(max(p.progressRatio ?? 0.0, 0.0), 1.0))
                }
            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Bill In").font(.caption2).foregroundColor(.secondary)
                    Text(p.billInLabel ?? "19 Days").font(.caption.bold())
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text((p.lowBalanceAlert ?? false) && !masked ? "● Low Balance" : "Bank Balance")
                        .font(.caption2)
                        .foregroundColor((p.lowBalanceAlert ?? false) && !masked ? debtRed : .secondary)
                    Text(p.bankBalanceDisplay ?? "Unavailable")
                        .font(.caption.bold())
                }
            }
        }
        .padding(12)
        .widgetURL(URL(string: "smsworkbench://today"))
    }
}

struct MoneyWidget: Widget {
    let kind: String = "MoneyWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: ConfigureMoneyWidgetIntent.self,
            provider: MoneyWidgetProvider()
        ) { entry in
            MoneyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Money Widget")
        .description("Track today's card and UPI spending, limit pace, bill countdown, and bank balance.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
