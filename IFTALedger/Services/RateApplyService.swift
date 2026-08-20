import Foundation
import SwiftData

enum RateApplyService {
    @MainActor
    static func apply(
        pack: RatePack,
        mode: RateApplyMode,
        context: ModelContext,
        settings: AppSettingsModel?
    ) throws -> (updated: Int, skipped: Int) {
        let existing = try context.fetch(FetchDescriptor<TaxRate>())
        var byCode = Dictionary(uniqueKeysWithValues: existing.map { ($0.jurisdictionCode, $0) })
        let edited = RateUpdateService.editedCodes()
        var updated = 0
        var skipped = 0

        for entry in pack.rates {
            if mode == .preserveUserEdits, edited.contains(entry.code) {
                skipped += 1
                continue
            }
            if let rate = byCode[entry.code] {
                rate.ratePerGallon = entry.ratePerGallon
                rate.surchargePerGallon = entry.surchargePerGallon
                rate.effectiveLabel = pack.label
                rate.updatedAt = .now
                updated += 1
            } else {
                let rate = TaxRate(
                    jurisdictionCode: entry.code,
                    ratePerGallon: entry.ratePerGallon,
                    surchargePerGallon: entry.surchargePerGallon,
                    effectiveLabel: pack.label
                )
                context.insert(rate)
                byCode[entry.code] = rate
                updated += 1
            }
            if mode == .replaceAll {
                // Cleared below after loop
            }
        }

        if mode == .replaceAll {
            RateUpdateService.clearEditedMarks()
        }

        settings?.ratesLabel = pack.label
        settings?.updatedAt = .now
        RateUpdateService.appliedPackId = pack.id
        try context.save()
        return (updated, skipped)
    }
}
