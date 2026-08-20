import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppSession.self) private var session
    @Environment(PurchaseManager.self) private var purchases
    @Environment(TrialStore.self) private var trial
    @Query private var settingsList: [AppSettingsModel]
    @Query private var vehicles: [VehicleProfile]
    @Query(sort: \TaxRate.jurisdictionCode) private var rates: [TaxRate]

    private var settings: AppSettingsModel? { settingsList.first }
    private var vehicle: VehicleProfile? { vehicles.first }

    var body: some View {
        @Bindable var session = session
        NavigationStack {
            List {
                Section(String(localized: "settings.purchase")) {
                    if purchases.isUnlocked || settings?.isUnlocked == true {
                        Label(String(localized: "settings.unlocked"), systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else if trial.isTrialActive {
                        Label(String(localized: "trial.active"), systemImage: "clock.fill")
                            .foregroundStyle(.orange)
                        Text(String(localized: "trial.banner \(trial.remainingTrialHoursText)"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button(String(localized: "settings.purchase")) {
                            Task {
                                let ok = await purchases.purchase()
                                if ok {
                                    settings?.isUnlocked = true
                                    try? modelContext.save()
                                }
                            }
                        }
                        .frame(minHeight: 48)
                    } else {
                        Button(String(localized: "settings.purchase")) {
                            Task { _ = await purchases.purchase() }
                        }
                        .frame(minHeight: 44)
                    }
                    Button(String(localized: "settings.restore")) {
                        Task { await purchases.restore() }
                    }
                    .frame(minHeight: 44)
#if DEBUG
                    Button(String(localized: "debug.unlock")) {
                        purchases.debugUnlock()
                        settings?.isUnlocked = true
                        try? modelContext.save()
                    }
                    Button(String(localized: "debug.resetTrial")) {
                        trial.debugResetTrial()
                    }
                    .font(.caption)
#endif
                }

                Section(String(localized: "settings.language")) {
                    Picker(String(localized: "settings.language"), selection: $session.language) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(String(localized: String.LocalizationValue(lang.localizationKey))).tag(lang)
                        }
                    }
                    .onChange(of: session.language) { _, newValue in
                        settings?.preferredLanguageCode = newValue.rawValue
                        settings?.updatedAt = .now
                        try? modelContext.save()
                    }
                }

                Section(String(localized: "settings.reminders")) {
                    Toggle(String(localized: "settings.reminders"), isOn: Binding(
                        get: { settings?.remindersEnabled ?? false },
                        set: { newValue in
                            Task {
                                if newValue {
                                    let ok = await ReminderService.requestAuthorization()
                                    settings?.remindersEnabled = ok
                                    if ok {
                                        await ReminderService.scheduleDeadlines(
                                            for: session.selectedQuarter,
                                            enabled: true
                                        )
                                    }
                                } else {
                                    settings?.remindersEnabled = false
                                    await ReminderService.scheduleDeadlines(
                                        for: session.selectedQuarter,
                                        enabled: false
                                    )
                                }
                                try? modelContext.save()
                            }
                        }
                    ))
                    .frame(minHeight: 44)
                }

                Section(String(localized: "settings.vehicle")) {
                    if let vehicle {
                        TextField(String(localized: "settings.vehicle"), text: Binding(
                            get: { vehicle.name },
                            set: {
                                vehicle.name = $0
                                vehicle.updatedAt = .now
                            }
                        ))
                        .frame(minHeight: 48)
                        TextField(String(localized: "settings.unit"), text: Binding(
                            get: { vehicle.unitNumber },
                            set: {
                                vehicle.unitNumber = $0
                                vehicle.updatedAt = .now
                            }
                        ))
                        .frame(minHeight: 48)
                    }
                }

                Section {
                    NavigationLink(String(localized: "settings.rates")) {
                        RatesListView(rates: rates)
                    }
                    .frame(minHeight: 52)
                }

                Section(String(localized: "settings.about")) {
                    Text(String(localized: "legal.body"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    if let label = settings?.ratesLabel {
                        Text(label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(String(localized: "settings.offline.note"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(String(localized: "settings.title"))
        }
    }
}

struct RatesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppSession.self) private var session
    @Query private var settingsList: [AppSettingsModel]
    let rates: [TaxRate]
    @State private var editing: TaxRate?
    @State private var showResetConfirm = false
    @State private var search = ""
    @State private var isUpdating = false
    @State private var pendingPack: RatePack?
    @State private var pendingOrigin = ""
    @State private var showApplyOptions = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false

    private var filteredRates: [TaxRate] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return rates }
        return rates.filter { rate in
            if rate.jurisdictionCode.localizedCaseInsensitiveContains(q) { return true }
            let name = JurisdictionCatalog.displayName(
                code: rate.jurisdictionCode,
                languageCode: session.effectiveLanguageCode
            )
            return name.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        List {
            Section {
                Text(String(localized: "rates.banner"))
                    .font(.caption)
                    .foregroundStyle(.orange)
                if let label = settingsList.first?.ratesLabel ?? rates.first?.effectiveLabel {
                    Text(label)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                if let packId = RateUpdateService.appliedPackId {
                    Text(String(localized: "rates.packId \(packId)"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button {
                    Task { await checkForUpdates() }
                } label: {
                    HStack {
                        Label(String(localized: "rates.update"), systemImage: "arrow.down.circle")
                        Spacer()
                        if isUpdating {
                            ProgressView()
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                }
                .disabled(isUpdating)

                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label(String(localized: "rates.reset"), systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                }

#if DEBUG
                Button {
                    Task { await loadDebugNextPack() }
                } label: {
                    Label(String(localized: "rates.debugNext"), systemImage: "hammer")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
#endif
            }

            ForEach(filteredRates, id: \.id) { rate in
                Button {
                    editing = rate
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(rate.jurisdictionCode)
                                    .font(.headline)
                                if RateUpdateService.editedCodes().contains(rate.jurisdictionCode) {
                                    Text(String(localized: "rates.edited.badge"))
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.orange)
                                }
                            }
                            Text(
                                JurisdictionCatalog.displayName(
                                    code: rate.jurisdictionCode,
                                    languageCode: session.effectiveLanguageCode
                                )
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(String(format: "%.4f", rate.combinedRate))
                            .font(.body.monospacedDigit())
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .foregroundStyle(.primary)
            }
        }
        .navigationTitle(String(localized: "settings.rates"))
        .searchable(text: $search, prompt: String(localized: "jurisdiction.search"))
        .confirmationDialog(
            String(localized: "rates.reset.confirm"),
            isPresented: $showResetConfirm,
            titleVisibility: .visible
        ) {
            Button(String(localized: "rates.reset"), role: .destructive) {
                try? SeedDataService.resetRatesToSeed(context: modelContext)
                settingsList.first?.ratesLabel = SeedDataService.seedRatesLabel
                RateUpdateService.appliedPackId = nil
                RateUpdateService.clearEditedMarks()
                try? modelContext.save()
            }
            Button(String(localized: "action.cancel"), role: .cancel) {}
        }
        .confirmationDialog(
            String(localized: "rates.apply.title"),
            isPresented: $showApplyOptions,
            titleVisibility: .visible
        ) {
            Button(String(localized: "rates.apply.all")) {
                applyPending(mode: .replaceAll)
            }
            Button(String(localized: "rates.apply.preserve")) {
                applyPending(mode: .preserveUserEdits)
            }
            Button(String(localized: "action.cancel"), role: .cancel) {
                pendingPack = nil
            }
        } message: {
            if let pack = pendingPack {
                Text(String(localized: "rates.apply.message \(pack.label) \(pendingOrigin)"))
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button(String(localized: "action.ok"), role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .sheet(item: Binding(
            get: { editing.map { RateEditIdent(id: $0.id, rate: $0) } },
            set: { editing = $0?.rate }
        )) { wrapper in
            RateEditorView(rate: wrapper.rate)
        }
    }

    @MainActor
    private func checkForUpdates() async {
        isUpdating = true
        defer { isUpdating = false }
        do {
            let (pack, origin) = try await RateUpdateService.fetchBestAvailable()
            if RateUpdateService.isAlreadyApplied(pack) {
                alertTitle = String(localized: "rates.uptodate.title")
                alertMessage = String(localized: "rates.uptodate.body \(pack.label)")
                showAlert = true
                return
            }
            pendingPack = pack
            pendingOrigin = origin
            showApplyOptions = true
        } catch {
            alertTitle = String(localized: "rates.update.failed")
            alertMessage = error.localizedDescription
            showAlert = true
        }
    }

#if DEBUG
    @MainActor
    private func loadDebugNextPack() async {
        isUpdating = true
        defer { isUpdating = false }
        do {
            let pack = try RateUpdateService.loadBundled(name: "next")
            if RateUpdateService.isAlreadyApplied(pack) {
                alertTitle = String(localized: "rates.uptodate.title")
                alertMessage = String(localized: "rates.uptodate.body \(pack.label)")
                showAlert = true
                return
            }
            pendingPack = pack
            pendingOrigin = "debug-next"
            showApplyOptions = true
        } catch {
            alertTitle = String(localized: "rates.update.failed")
            alertMessage = error.localizedDescription
            showAlert = true
        }
    }
#endif

    private func applyPending(mode: RateApplyMode) {
        guard let pack = pendingPack else { return }
        do {
            let result = try RateApplyService.apply(
                pack: pack,
                mode: mode,
                context: modelContext,
                settings: settingsList.first
            )
            alertTitle = String(localized: "rates.apply.done.title")
            alertMessage = String(
                localized: "rates.apply.done.body \(result.updated) \(result.skipped)"
            )
            showAlert = true
        } catch {
            alertTitle = String(localized: "rates.update.failed")
            alertMessage = error.localizedDescription
            showAlert = true
        }
        pendingPack = nil
    }
}

private struct RateEditIdent: Identifiable {
    let id: UUID
    let rate: TaxRate
}

struct RateEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let rate: TaxRate
    @State private var rateText = ""
    @State private var surchargeText = ""

    var body: some View {
        NavigationStack {
            Form {
                Text(rate.jurisdictionCode)
                    .font(.largeTitle.weight(.bold))
                TextField(String(localized: "rates.rate"), text: $rateText)
                    .keyboardType(.decimalPad)
                    .font(.title2)
                TextField(String(localized: "rates.surcharge"), text: $surchargeText)
                    .keyboardType(.decimalPad)
                    .font(.title2)
            }
            .navigationTitle(String(localized: "settings.rates"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "action.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "action.save")) { save() }
                }
            }
            .onAppear {
                rateText = String(format: "%.4f", rate.ratePerGallon)
                surchargeText = String(format: "%.4f", rate.surchargePerGallon)
            }
            .safeAreaInset(edge: .bottom) {
                Button(String(localized: "action.save")) { save() }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding()
            }
        }
    }

    private func save() {
        guard let value = Double(rateText.replacingOccurrences(of: ",", with: ".")) else { return }
        rate.ratePerGallon = value
        rate.surchargePerGallon = Double(surchargeText.replacingOccurrences(of: ",", with: ".")) ?? 0
        rate.updatedAt = .now
        RateUpdateService.markEdited(code: rate.jurisdictionCode)
        try? modelContext.save()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        dismiss()
    }
}
