import Foundation
import PDFKit
import UIKit

enum PDFExportService {
    static func makePDF(
        report: QuarterReport,
        vehicleName: String,
        ratesLabel: String,
        languageCode: String
    ) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let isTR = languageCode.hasPrefix("tr")
        let title = isTR ? "IFTA Ledger — Çeyrek Özeti" : "IFTA Ledger — Quarterly Summary"
        let disclaimer = isTR
            ? "Bu belge dosyalama için hazırlanmış bir özettir; resmi IFTA beyanı veya doğruluk garantisi değildir. Oranları kendi yetki alanınızdan doğrulayın."
            : "This document is a filing-ready summary for your records. It is not an official IFTA return and does not guarantee filing accuracy. Verify rates with your base jurisdiction before filing."

        return renderer.pdfData { context in
            context.beginPage()
            var y: CGFloat = 40
            let left: CGFloat = 40
            let width = pageRect.width - 80

            func draw(_ text: String, font: UIFont, color: UIColor = .black) {
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color
                ]
                let rect = CGRect(x: left, y: y, width: width, height: 800)
                text.draw(in: rect, withAttributes: attrs)
                let size = (text as NSString).boundingRect(
                    with: CGSize(width: width, height: 800),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: attrs,
                    context: nil
                ).size
                y += ceil(size.height) + 8
            }

            draw(title, font: .boldSystemFont(ofSize: 18))
            draw(report.quarter.label, font: .systemFont(ofSize: 14))
            draw((isTR ? "Araç: " : "Vehicle: ") + vehicleName, font: .systemFont(ofSize: 12))
            draw((isTR ? "Oran etiketi: " : "Rates label: ") + ratesLabel, font: .systemFont(ofSize: 11), color: .darkGray)

            let mpgText: String
            if let mpg = report.fleetMPG {
                mpgText = String(format: "%.2f", mpg)
            } else {
                mpgText = "—"
            }
            draw(
                String(format: (isTR ? "Toplam mil: %.1f  |  Toplam galon: %.2f  |  Filo MPG: %@" : "Total miles: %.1f  |  Total gallons: %.2f  |  Fleet MPG: %@"),
                       report.totalMiles, report.totalGallons, mpgText),
                font: .systemFont(ofSize: 12)
            )
            draw(
                String(format: (isTR ? "Net vergi (ödenen+/kredi−): $%.2f" : "Net tax (owed+/credit−): $%.2f"), report.netTax),
                font: .boldSystemFont(ofSize: 13)
            )

            y += 8
            let header = isTR
                ? "Kod | Mil | Alınan gal | Vergiye tabi | Net | Oran | Vergi"
                : "Code | Miles | Purchased gal | Taxable | Net | Rate | Tax"
            draw(header, font: .boldSystemFont(ofSize: 10))

            for row in report.rows {
                let line = String(
                    format: "%@ | %.1f | %.2f | %.2f | %.2f | %.4f | $%.2f",
                    row.jurisdictionCode,
                    row.miles,
                    row.gallonsPurchased,
                    row.taxableGallons,
                    row.netTaxableGallons,
                    row.combinedRate,
                    row.taxOwed
                )
                if y > pageRect.height - 80 {
                    context.beginPage()
                    y = 40
                }
                draw(line, font: .monospacedSystemFont(ofSize: 9, weight: .regular))
            }

            if y > pageRect.height - 100 {
                context.beginPage()
                y = 40
            }
            y += 12
            draw(disclaimer, font: .systemFont(ofSize: 9), color: .darkGray)
        }
    }
}

enum CSVExportService {
    static func makeSummaryCSV(report: QuarterReport) -> String {
        var lines: [String] = []
        lines.append("jurisdiction,miles,gallons_purchased,taxable_gallons,net_taxable_gallons,rate_per_gallon,surcharge_per_gallon,tax_owed")
        for row in report.rows {
            lines.append([
                row.jurisdictionCode,
                format(row.miles),
                format(row.gallonsPurchased),
                format(row.taxableGallons),
                format(row.netTaxableGallons),
                format(row.ratePerGallon),
                format(row.surchargePerGallon),
                format(row.taxOwed)
            ].joined(separator: ","))
        }
        lines.append("")
        lines.append("totals,total_miles,total_gallons,fleet_mpg,net_tax")
        let mpg = report.fleetMPG.map(format) ?? ""
        lines.append(["TOTAL", format(report.totalMiles), format(report.totalGallons), mpg, format(report.netTax)].joined(separator: ","))
        return lines.joined(separator: "\n")
    }

    static func makeMileageCSV(_ entries: [MileageEntry]) -> String {
        var lines = ["date,jurisdiction,miles,odometer_start,odometer_end,notes"]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        for e in entries.sorted(by: { $0.date < $1.date }) {
            lines.append([
                formatter.string(from: e.date),
                e.jurisdictionCode,
                format(e.miles),
                e.odometerStart.map(format) ?? "",
                e.odometerEnd.map(format) ?? "",
                csvEscape(e.notes)
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    static func makeFuelCSV(_ entries: [FuelEntry]) -> String {
        var lines = ["date,jurisdiction,gallons,price_per_gallon,total_amount,fuel_type,vendor,notes"]
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        for e in entries.sorted(by: { $0.date < $1.date }) {
            lines.append([
                formatter.string(from: e.date),
                e.jurisdictionCode,
                format(e.gallons),
                e.pricePerGallon.map(format) ?? "",
                e.totalAmount.map(format) ?? "",
                e.fuelTypeRaw,
                csvEscape(e.vendor),
                csvEscape(e.notes)
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    private static func format(_ value: Double) -> String {
        String(format: "%.4f", value)
    }

    private static func csvEscape(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }
}
