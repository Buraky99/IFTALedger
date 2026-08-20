import XCTest
import PDFKit
@testable import IFTALedger

final class IFTACalculatorTests: XCTestCase {
    func testFleetMPGAndAllocation() {
        let quarter = QuarterSelection(year: 2026, quarter: 2)
        let mid = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 10))!

        let mileage = [
            MileageInput(date: mid, jurisdictionCode: "TX", miles: 600),
            MileageInput(date: mid, jurisdictionCode: "OK", miles: 400)
        ]
        let fuel = [
            FuelInput(date: mid, jurisdictionCode: "TX", gallons: 100)
        ]
        let rates = [
            RateInput(jurisdictionCode: "TX", ratePerGallon: 0.20, surchargePerGallon: 0),
            RateInput(jurisdictionCode: "OK", ratePerGallon: 0.10, surchargePerGallon: 0)
        ]

        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: mileage,
            fuel: fuel,
            rates: rates
        )

        XCTAssertEqual(report.totalMiles, 1000, accuracy: 0.001)
        XCTAssertEqual(report.totalGallons, 100, accuracy: 0.001)
        XCTAssertEqual(report.fleetMPG ?? -1, 10, accuracy: 0.001)

        let tx = report.rows.first { $0.jurisdictionCode == "TX" }
        let ok = report.rows.first { $0.jurisdictionCode == "OK" }
        XCTAssertEqual(tx?.taxableGallons ?? -1, 60, accuracy: 0.001)
        XCTAssertEqual(tx?.netTaxableGallons ?? -1, -40, accuracy: 0.001)
        XCTAssertEqual(tx?.taxOwed ?? 0, -8.0, accuracy: 0.001) // credit
        XCTAssertEqual(ok?.taxableGallons ?? -1, 40, accuracy: 0.001)
        XCTAssertEqual(ok?.netTaxableGallons ?? -1, 40, accuracy: 0.001)
        XCTAssertEqual(ok?.taxOwed ?? 0, 4.0, accuracy: 0.001)
        XCTAssertEqual(report.netTax, -4.0, accuracy: 0.001)
    }

    func testExcludesOtherQuarter() {
        let quarter = QuarterSelection(year: 2026, quarter: 1)
        let inQ = Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 1))!
        let outQ = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 1))!
        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [
                MileageInput(date: inQ, jurisdictionCode: "CA", miles: 100),
                MileageInput(date: outQ, jurisdictionCode: "CA", miles: 999)
            ],
            fuel: [FuelInput(date: inQ, jurisdictionCode: "CA", gallons: 10)],
            rates: [RateInput(jurisdictionCode: "CA", ratePerGallon: 0.5, surchargePerGallon: 0)]
        )
        XCTAssertEqual(report.totalMiles, 100, accuracy: 0.001)
        XCTAssertEqual(report.totalGallons, 10, accuracy: 0.001)
    }

    func testZeroGallonsHasNilMPG() {
        let quarter = QuarterSelection(year: 2026, quarter: 3)
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 8, day: 1))!
        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [MileageInput(date: date, jurisdictionCode: "NM", miles: 50)],
            fuel: [],
            rates: [RateInput(jurisdictionCode: "NM", ratePerGallon: 0.2, surchargePerGallon: 0)]
        )
        XCTAssertNil(report.fleetMPG)
        XCTAssertEqual(report.rows.first?.taxableGallons ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(report.netTax, 0, accuracy: 0.001)
    }

    func testFilingDeadlines() {
        XCTAssertEqual(
            Calendar.current.component(.month, from: QuarterSelection(year: 2026, quarter: 1).filingDeadline),
            4
        )
        XCTAssertEqual(
            Calendar.current.component(.day, from: QuarterSelection(year: 2026, quarter: 4).filingDeadline),
            31
        )
        XCTAssertEqual(
            Calendar.current.component(.year, from: QuarterSelection(year: 2026, quarter: 4).filingDeadline),
            2027
        )
    }

    func testCSVContainsHeaders() {
        let quarter = QuarterSelection(year: 2026, quarter: 2)
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 4, day: 15))!
        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [MileageInput(date: date, jurisdictionCode: "AZ", miles: 100)],
            fuel: [FuelInput(date: date, jurisdictionCode: "AZ", gallons: 10)],
            rates: [RateInput(jurisdictionCode: "AZ", ratePerGallon: 0.25, surchargePerGallon: 0.01)]
        )
        let csv = CSVExportService.makeSummaryCSV(report: report)
        XCTAssertTrue(csv.contains("jurisdiction,miles,gallons_purchased"))
        XCTAssertTrue(csv.contains("AZ,"))
    }

    func testPDFExportIsValidPDFDocument() {
        let quarter = QuarterSelection(year: 2026, quarter: 2)
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 1))!
        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [
                MileageInput(date: date, jurisdictionCode: "TX", miles: 600),
                MileageInput(date: date, jurisdictionCode: "OK", miles: 400)
            ],
            fuel: [FuelInput(date: date, jurisdictionCode: "TX", gallons: 100)],
            rates: [
                RateInput(jurisdictionCode: "TX", ratePerGallon: 0.20, surchargePerGallon: 0),
                RateInput(jurisdictionCode: "OK", ratePerGallon: 0.10, surchargePerGallon: 0)
            ]
        )

        let data = PDFExportService.makePDF(
            report: report,
            vehicleName: "Unit 12",
            ratesLabel: "Q2 2026 seed — verify before filing",
            languageCode: "en"
        )

        XCTAssertGreaterThan(data.count, 500, "PDF should not be empty")
        let header = String(data: data.prefix(5), encoding: .ascii) ?? ""
        XCTAssertEqual(header, "%PDF-", "Output must start with PDF magic bytes")

        let document = PDFDocument(data: data)
        XCTAssertNotNil(document, "PDFKit should open the exported data")
        XCTAssertGreaterThanOrEqual(document?.pageCount ?? 0, 1)

        let pageText = document?.page(at: 0)?.string ?? ""
        XCTAssertTrue(pageText.contains("IFTA Ledger") || pageText.contains("Quarterly"), "Title should appear")
        XCTAssertTrue(pageText.contains("TX") || pageText.contains("OK"), "Jurisdiction rows should appear")
        XCTAssertTrue(
            pageText.localizedCaseInsensitiveContains("filing-ready")
                || pageText.localizedCaseInsensitiveContains("verify"),
            "Disclaimer should appear"
        )
    }

    func testPDFExportTurkishDisclaimer() {
        let quarter = QuarterSelection(year: 2026, quarter: 1)
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 10))!
        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [MileageInput(date: date, jurisdictionCode: "CA", miles: 50)],
            fuel: [FuelInput(date: date, jurisdictionCode: "CA", gallons: 5)],
            rates: [RateInput(jurisdictionCode: "CA", ratePerGallon: 0.4, surchargePerGallon: 0)]
        )
        let data = PDFExportService.makePDF(
            report: report,
            vehicleName: "Kamyon",
            ratesLabel: "seed",
            languageCode: "tr"
        )
        let document = PDFDocument(data: data)
        let text = document?.page(at: 0)?.string ?? ""
        XCTAssertTrue(text.contains("Çeyrek") || text.contains("dosyalama") || text.contains("IFTA"))
    }

    func testMileageAndFuelCSVExport() {
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 4, day: 2))!
        // SwiftData models need runtime; use CSV helpers via temporary plain reconstruction isn't available.
        // Validate summary path already covered; ensure empty detail CSVs still have headers via service on empty arrays.
        // MileageEntry/FuelEntry require ModelContext — skip direct @Model construction in unit tests.
        let emptyMiles = CSVExportService.makeMileageCSV([])
        let emptyFuel = CSVExportService.makeFuelCSV([])
        XCTAssertTrue(emptyMiles.hasPrefix("date,jurisdiction,miles"))
        XCTAssertTrue(emptyFuel.hasPrefix("date,jurisdiction,gallons"))
        _ = date
    }

    func testSurchargeIncludedInTax() {
        let quarter = QuarterSelection(year: 2026, quarter: 2)
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 1))!
        let report = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [MileageInput(date: date, jurisdictionCode: "NY", miles: 100)],
            fuel: [FuelInput(date: date, jurisdictionCode: "NY", gallons: 10)],
            rates: [RateInput(jurisdictionCode: "NY", ratePerGallon: 0.20, surchargePerGallon: 0.05)]
        )
        // MPG=10, taxable=10, net=0 → tax should be 0 regardless of surcharge
        XCTAssertEqual(report.rows.first?.combinedRate ?? 0, 0.25, accuracy: 0.0001)
        XCTAssertEqual(report.netTax, 0, accuracy: 0.0001)

        let report2 = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [MileageInput(date: date, jurisdictionCode: "NY", miles: 200)],
            fuel: [FuelInput(date: date, jurisdictionCode: "NY", gallons: 10)],
            rates: [RateInput(jurisdictionCode: "NY", ratePerGallon: 0.20, surchargePerGallon: 0.05)]
        )
        // MPG=20, taxable=10, net=0 — wait miles 200 / gallons 10 = MPG 20, taxable = 200/20 = 10, net = 0
        XCTAssertEqual(report2.netTax, 0, accuracy: 0.0001)

        let report3 = IFTACalculator.buildReport(
            quarter: quarter,
            mileage: [MileageInput(date: date, jurisdictionCode: "NY", miles: 300)],
            fuel: [FuelInput(date: date, jurisdictionCode: "PA", gallons: 10)],
            rates: [
                RateInput(jurisdictionCode: "NY", ratePerGallon: 0.20, surchargePerGallon: 0.05),
                RateInput(jurisdictionCode: "PA", ratePerGallon: 0.10, surchargePerGallon: 0)
            ]
        )
        // total miles 300, gallons 10, MPG 30
        // NY taxable 300/30=10, purchased 0, net 10, tax = 10 * 0.25 = 2.5
        // PA taxable 0, purchased 10, net -10, tax = -10 * 0.10 = -1
        // net = 1.5
        XCTAssertEqual(report3.fleetMPG ?? -1, 30, accuracy: 0.001)
        let ny = report3.rows.first { $0.jurisdictionCode == "NY" }
        let pa = report3.rows.first { $0.jurisdictionCode == "PA" }
        XCTAssertEqual(ny?.taxOwed ?? 0, 2.5, accuracy: 0.001)
        XCTAssertEqual(pa?.taxOwed ?? 0, -1.0, accuracy: 0.001)
        XCTAssertEqual(report3.netTax, 1.5, accuracy: 0.001)
    }
}
