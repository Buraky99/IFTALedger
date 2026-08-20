import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(AppSession.self) private var session
    @Environment(PurchaseManager.self) private var purchases
    @State private var selectedTab = 0
    @State private var showMileageSheet = false
    @State private var showFuelSheet = false

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                onLogMiles: {
                    selectedTab = 1
                    showMileageSheet = true
                },
                onLogFuel: {
                    selectedTab = 2
                    showFuelSheet = true
                }
            )
            .tabItem { Label(String(localized: "tab.home"), systemImage: "house.fill") }
            .tag(0)

            MilesListView(showAdd: $showMileageSheet)
                .tabItem { Label(String(localized: "tab.miles"), systemImage: "road.lanes") }
                .tag(1)

            FuelListView(showAdd: $showFuelSheet)
                .tabItem { Label(String(localized: "tab.fuel"), systemImage: "fuelpump.fill") }
                .tag(2)

            ReportView()
                .tabItem { Label(String(localized: "tab.report"), systemImage: "doc.text.fill") }
                .tag(3)

            SettingsView()
                .tabItem { Label(String(localized: "tab.more"), systemImage: "ellipsis.circle.fill") }
                .tag(4)
        }
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(PurchaseManager.self) private var purchases
    @Environment(AppSession.self) private var session
    @Environment(TrialStore.self) private var trial
    @Query private var settingsList: [AppSettingsModel]
    @State private var didSeed = false
    @State private var trialTick = Date()

    private var settings: AppSettingsModel? { settingsList.first }

    private var hasPaidAccess: Bool {
        purchases.isUnlocked || settings?.isUnlocked == true
    }

    private var hasAccess: Bool {
        _ = trialTick
        return hasPaidAccess || trial.isTrialActive
    }

    var body: some View {
        Group {
            if settings?.hasCompletedOnboarding != true {
                OnboardingView {
                    ensureSettings().hasCompletedOnboarding = true
                    try? modelContext.save()
                }
            } else if !hasAccess {
                PaywallView(
                    hasConsumedFreeTrial: trial.hasConsumedFreeTrial,
                    onPurchased: {
                        let s = ensureSettings()
                        s.isUnlocked = true
                        s.updatedAt = .now
                        try? modelContext.save()
                    },
                    onStartFreeTrial: {
                        _ = trial.startTrialIfAvailable()
                        trialTick = Date()
                    }
                )
            } else {
                MainTabView()
            }
        }
        .environment(\.locale, session.locale)
        .task {
            if !didSeed {
                try? SeedDataService.seedIfNeeded(context: modelContext)
                didSeed = true
            }
            if let code = settings?.preferredLanguageCode,
               let lang = AppLanguage(rawValue: code) {
                session.language = lang
            }
            trial.refresh()
            await purchases.loadProduct()
            await purchases.refreshEntitlements()
            if purchases.isUnlocked {
                let s = ensureSettings()
                s.isUnlocked = true
                try? modelContext.save()
            }
        }
        .onChange(of: purchases.isUnlocked) { _, unlocked in
            if unlocked {
                let s = ensureSettings()
                s.isUnlocked = true
                try? modelContext.save()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                trial.refresh()
                trialTick = Date()
            }
        }
        // While app stays open (or backgrounded without kill), expire trial by wall clock.
        .onReceive(Timer.publish(every: 30, on: .main, in: .common).autoconnect()) { now in
            trial.refresh()
            if !trial.isTrialActive {
                trialTick = now
            }
        }
    }

    @discardableResult
    private func ensureSettings() -> AppSettingsModel {
        if let settings { return settings }
        let created = AppSettingsModel()
        modelContext.insert(created)
        return created
    }
}
