import Foundation
import SwiftData

@Model
final class MileageEntry {
    var id: UUID
    var date: Date
    var jurisdictionCode: String
    var miles: Double
    var odometerStart: Double?
    var odometerEnd: Double?
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    init(
        date: Date = .now,
        jurisdictionCode: String,
        miles: Double,
        odometerStart: Double? = nil,
        odometerEnd: Double? = nil,
        notes: String = ""
    ) {
        self.id = UUID()
        self.date = date
        self.jurisdictionCode = jurisdictionCode
        self.miles = miles
        self.odometerStart = odometerStart
        self.odometerEnd = odometerEnd
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}

@Model
final class FuelEntry {
    var id: UUID
    var date: Date
    var jurisdictionCode: String
    var gallons: Double
    var pricePerGallon: Double?
    var totalAmount: Double?
    var fuelTypeRaw: String
    var vendor: String
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    var fuelType: FuelType {
        get { FuelType(rawValue: fuelTypeRaw) ?? .diesel }
        set { fuelTypeRaw = newValue.rawValue }
    }

    init(
        date: Date = .now,
        jurisdictionCode: String,
        gallons: Double,
        pricePerGallon: Double? = nil,
        totalAmount: Double? = nil,
        fuelType: FuelType = .diesel,
        vendor: String = "",
        notes: String = ""
    ) {
        self.id = UUID()
        self.date = date
        self.jurisdictionCode = jurisdictionCode
        self.gallons = gallons
        self.pricePerGallon = pricePerGallon
        self.totalAmount = totalAmount
        self.fuelTypeRaw = fuelType.rawValue
        self.vendor = vendor
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}

enum FuelType: String, CaseIterable, Identifiable, Codable {
    case diesel
    case gasoline

    var id: String { rawValue }

    var localizationKey: String {
        switch self {
        case .diesel: return "fuel.type.diesel"
        case .gasoline: return "fuel.type.gasoline"
        }
    }
}

@Model
final class TaxRate {
    var id: UUID
    var jurisdictionCode: String
    var ratePerGallon: Double
    var surchargePerGallon: Double
    var effectiveLabel: String
    var updatedAt: Date

    init(
        jurisdictionCode: String,
        ratePerGallon: Double,
        surchargePerGallon: Double = 0,
        effectiveLabel: String
    ) {
        self.id = UUID()
        self.jurisdictionCode = jurisdictionCode
        self.ratePerGallon = ratePerGallon
        self.surchargePerGallon = surchargePerGallon
        self.effectiveLabel = effectiveLabel
        self.updatedAt = .now
    }

    var combinedRate: Double { ratePerGallon + surchargePerGallon }
}

@Model
final class VehicleProfile {
    var id: UUID
    var name: String
    var unitNumber: String
    var updatedAt: Date

    init(name: String = "Primary Truck", unitNumber: String = "") {
        self.id = UUID()
        self.name = name
        self.unitNumber = unitNumber
        self.updatedAt = .now
    }
}

@Model
final class AppSettingsModel {
    var id: UUID
    var hasCompletedOnboarding: Bool
    /// Persistent unlock from StoreKit purchase (or DEBUG permanent unlock).
    var isUnlocked: Bool
    var remindersEnabled: Bool
    var preferredLanguageCode: String
    var ratesLabel: String
    var updatedAt: Date

    init(
        hasCompletedOnboarding: Bool = false,
        isUnlocked: Bool = false,
        remindersEnabled: Bool = false,
        preferredLanguageCode: String = "system",
        ratesLabel: String = "Q2 2026 seed — verify before filing"
    ) {
        self.id = UUID()
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.isUnlocked = isUnlocked
        self.remindersEnabled = remindersEnabled
        self.preferredLanguageCode = preferredLanguageCode
        self.ratesLabel = ratesLabel
        self.updatedAt = .now
    }
}
