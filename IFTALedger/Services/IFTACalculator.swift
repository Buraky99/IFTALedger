import Foundation

struct JurisdictionSummary: Identifiable, Hashable {
    var id: String { jurisdictionCode }
    let jurisdictionCode: String
    let miles: Double
    let gallonsPurchased: Double
    let taxableGallons: Double
    let netTaxableGallons: Double
    let ratePerGallon: Double
    let surchargePerGallon: Double
    let taxOwed: Double

    var combinedRate: Double { ratePerGallon + surchargePerGallon }
}

struct QuarterReport: Hashable {
    let quarter: QuarterSelection
    let totalMiles: Double
    let totalGallons: Double
    let fleetMPG: Double?
    let rows: [JurisdictionSummary]
    let netTax: Double

    var hasData: Bool { totalMiles > 0 || totalGallons > 0 }
}

struct MileageInput: Hashable {
    let date: Date
    let jurisdictionCode: String
    let miles: Double
}

struct FuelInput: Hashable {
    let date: Date
    let jurisdictionCode: String
    let gallons: Double
}

struct RateInput: Hashable {
    let jurisdictionCode: String
    let ratePerGallon: Double
    let surchargePerGallon: Double
}

enum IFTACalculator {
    /// Standard IFTA-style allocation:
    /// fleet MPG = total miles / total gallons
    /// taxable gallons_j = miles_j / MPG
    /// net taxable_j = taxable_j - gallons purchased_j
    /// tax_j = net taxable_j * (rate + surcharge)
    static func buildReport(
        quarter: QuarterSelection,
        mileage: [MileageEntry],
        fuel: [FuelEntry],
        rates: [TaxRate]
    ) -> QuarterReport {
        buildReport(
            quarter: quarter,
            mileage: mileage.map {
                MileageInput(date: $0.date, jurisdictionCode: $0.jurisdictionCode, miles: $0.miles)
            },
            fuel: fuel.map {
                FuelInput(date: $0.date, jurisdictionCode: $0.jurisdictionCode, gallons: $0.gallons)
            },
            rates: rates.map {
                RateInput(
                    jurisdictionCode: $0.jurisdictionCode,
                    ratePerGallon: $0.ratePerGallon,
                    surchargePerGallon: $0.surchargePerGallon
                )
            }
        )
    }

    static func buildReport(
        quarter: QuarterSelection,
        mileage: [MileageInput],
        fuel: [FuelInput],
        rates: [RateInput]
    ) -> QuarterReport {
        let milesInQuarter = mileage.filter { quarter.contains($0.date) }
        let fuelInQuarter = fuel.filter { quarter.contains($0.date) }

        let totalMiles = milesInQuarter.reduce(0) { $0 + $1.miles }
        let totalGallons = fuelInQuarter.reduce(0) { $0 + $1.gallons }
        let fleetMPG: Double? = totalGallons > 0 ? totalMiles / totalGallons : nil

        var milesByCode: [String: Double] = [:]
        for entry in milesInQuarter {
            milesByCode[entry.jurisdictionCode, default: 0] += entry.miles
        }

        var gallonsByCode: [String: Double] = [:]
        for entry in fuelInQuarter {
            gallonsByCode[entry.jurisdictionCode, default: 0] += entry.gallons
        }

        let rateMap = Dictionary(uniqueKeysWithValues: rates.map { ($0.jurisdictionCode, $0) })
        let codes = Set(milesByCode.keys).union(gallonsByCode.keys).sorted()

        let rows: [JurisdictionSummary] = codes.map { code in
            let miles = milesByCode[code] ?? 0
            let purchased = gallonsByCode[code] ?? 0
            let taxable: Double
            if let mpg = fleetMPG, mpg > 0 {
                taxable = miles / mpg
            } else {
                taxable = 0
            }
            let net = taxable - purchased
            let rate = rateMap[code]
            let rateValue = rate?.ratePerGallon ?? 0
            let surcharge = rate?.surchargePerGallon ?? 0
            let tax = net * (rateValue + surcharge)
            return JurisdictionSummary(
                jurisdictionCode: code,
                miles: miles,
                gallonsPurchased: purchased,
                taxableGallons: taxable,
                netTaxableGallons: net,
                ratePerGallon: rateValue,
                surchargePerGallon: surcharge,
                taxOwed: tax
            )
        }

        let netTax = rows.reduce(0) { $0 + $1.taxOwed }
        return QuarterReport(
            quarter: quarter,
            totalMiles: totalMiles,
            totalGallons: totalGallons,
            fleetMPG: fleetMPG,
            rows: rows,
            netTax: netTax
        )
    }
}
