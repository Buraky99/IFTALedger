import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(AppSession.self) private var session
    @Environment(TrialStore.self) private var trial
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MileageEntry.date, order: .reverse) private var mileage: [MileageEntry]
    @Query(sort: \FuelEntry.date, order: .reverse) private var fuel: [FuelEntry]
    @Query private var rates: [TaxRate]
    @Query private var settingsList: [AppSettingsModel]

    let onLogMiles: () -> Void
    let onLogFuel: () -> Void

    @State private var showQuarterRatePrompt = false

    private var report: QuarterReport {
        IFTACalculator.buildReport(
            quarter: session.selectedQuarter,
            mileage: mileage,
            fuel: fuel,
            rates: rates
        )
    }

    var body: some View {
        @Bindable var session = session
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(String(localized: "home.tagline"))
                        .font(.body)
                        .foregroundStyle(.secondary)

                    if trial.isTrialActive && !(settingsList.first?.isUnlocked == true) {
                        Text(String(localized: "trial.banner \(trial.remainingTrialHoursText)"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.orange)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    }

                    QuarterPickerView(selection: $session.selectedQuarter)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(String(localized: "home.deadline"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(session.selectedQuarter.filingDeadline, style: .date)
                            .font(.title3.weight(.semibold))
                        Text(deadlineSubtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .accessibilityElement(children: .combine)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(
                            title: String(localized: "home.total.miles"),
                            value: String(format: "%.1f", report.totalMiles)
                        )
                        StatCard(
                            title: String(localized: "home.total.gallons"),
                            value: String(format: "%.2f", report.totalGallons)
                        )
                        StatCard(
                            title: String(localized: "report.fleet.mpg"),
                            value: report.fleetMPG.map { String(format: "%.2f", $0) } ?? "—"
                        )
                        StatCard(
                            title: String(localized: "home.net.tax"),
                            value: String(format: "$%.2f", report.netTax)
                        )
                    }

                    if let label = settingsList.first?.ratesLabel {
                        Text(label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(String(localized: "rates.banner"))
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }

                    LargeRowButton(
                        title: String(localized: "home.quick.miles"),
                        systemImage: "plus.circle.fill",
                        action: onLogMiles
                    )
                    LargeRowButton(
                        title: String(localized: "home.quick.fuel"),
                        systemImage: "fuelpump.circle.fill",
                        action: onLogFuel
                    )
                }
                .padding(20)
            }
            .navigationTitle(String(localized: "home.title"))
            .alert(String(localized: "rates.quarterPrompt.title"), isPresented: $showQuarterRatePrompt) {
                Button(String(localized: "rates.quarterPrompt.later"), role: .cancel) {
                    RateUpdateService.markQuarterPromptShown()
                }
                Button(String(localized: "rates.update")) {
                    RateUpdateService.markQuarterPromptShown()
                }
            } message: {
                Text(String(localized: "rates.quarterPrompt.body"))
            }
            .onAppear {
                if RateUpdateService.shouldPromptForNewQuarter() {
                    showQuarterRatePrompt = true
                }
            }
        }
    }

    private var deadlineSubtitle: String {
        let deadline = session.selectedQuarter.filingDeadline
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: .now),
            to: Calendar.current.startOfDay(for: deadline)
        ).day ?? 0
        if days < 0 {
            return String(localized: "home.deadline.passed")
        }
        return String(localized: "home.days.until \(days)")
    }
}
