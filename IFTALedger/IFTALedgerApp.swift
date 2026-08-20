import SwiftUI
import SwiftData

@main
struct IFTALedgerApp: App {
    @State private var session = AppSession()
    @State private var purchases = PurchaseManager()
    @State private var trial = TrialStore.shared

    private let container: ModelContainer = {
        Persistence.makeContainer()
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .environment(purchases)
                .environment(trial)
                .preferredColorScheme(nil)
        }
        .modelContainer(container)
    }
}

enum Persistence {
    static func makeContainer() -> ModelContainer {
        let schema = Schema([
            MileageEntry.self,
            FuelEntry.self,
            TaxRate.self,
            VehicleProfile.self,
            AppSettingsModel.self
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Pre-release recovery: wipe incompatible store (e.g. failed lightweight migration)
            // so the app can launch after schema changes during development.
            Self.deleteStoreFiles()
            do {
                return try ModelContainer(for: schema, configurations: [config])
            } catch {
                fatalError("Failed to create ModelContainer after store reset: \(error)")
            }
        }
    }

    private static func deleteStoreFiles() {
        let fm = FileManager.default
        guard let appSupport = try? fm.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: false
        ) else { return }

        let names = [
            "default.store",
            "default.store-shm",
            "default.store-wal",
            "default.store.sqlite",
            "default.store.sqlite-shm",
            "default.store.sqlite-wal"
        ]
        for name in names {
            let url = appSupport.appendingPathComponent(name)
            try? fm.removeItem(at: url)
        }
    }
}
