import Foundation
import SwiftData

enum SeedDataService {
    /// Illustrative seed rates for development / first launch.
    /// NOT official IFTA figures — labeled in UI for verification.
    static let seedRatesLabel = "Q2 2026 seed — verify before filing"

    static func seedIfNeeded(context: ModelContext) throws {
        let rateDescriptor = FetchDescriptor<TaxRate>()
        let existingRates = try context.fetch(rateDescriptor)
        if existingRates.isEmpty {
            for jurisdiction in JurisdictionCatalog.all {
                let rate = illustrativeRate(for: jurisdiction.code)
                context.insert(
                    TaxRate(
                        jurisdictionCode: jurisdiction.code,
                        ratePerGallon: rate,
                        surchargePerGallon: 0,
                        effectiveLabel: seedRatesLabel
                    )
                )
            }
        }

        let vehicleDescriptor = FetchDescriptor<VehicleProfile>()
        if try context.fetch(vehicleDescriptor).isEmpty {
            context.insert(VehicleProfile())
        }

        let settingsDescriptor = FetchDescriptor<AppSettingsModel>()
        if try context.fetch(settingsDescriptor).isEmpty {
            context.insert(AppSettingsModel(ratesLabel: seedRatesLabel))
        }

        try context.save()
    }

    static func resetRatesToSeed(context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<TaxRate>())
        for rate in existing {
            context.delete(rate)
        }
        for jurisdiction in JurisdictionCatalog.all {
            let value = illustrativeRate(for: jurisdiction.code)
            context.insert(
                TaxRate(
                    jurisdictionCode: jurisdiction.code,
                    ratePerGallon: value,
                    surchargePerGallon: 0,
                    effectiveLabel: seedRatesLabel
                )
            )
        }
        try context.save()
    }

    /// Deterministic placeholder rates so math is testable offline.
    private static func illustrativeRate(for code: String) -> Double {
        let scalars = code.unicodeScalars.map { Int($0.value) }.reduce(0, +)
        let base = 0.18 + Double(scalars % 25) / 100.0
        return (base * 1000).rounded() / 1000
    }
}
