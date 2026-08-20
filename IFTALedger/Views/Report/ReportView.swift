import SwiftUI
import SwiftData

struct ReportView: View {
    @Environment(AppSession.self) private var session
    @Query(sort: \MileageEntry.date) private var mileage: [MileageEntry]
    @Query(sort: \FuelEntry.date) private var fuel: [FuelEntry]
    @Query private var rates: [TaxRate]
    @Query private var vehicles: [VehicleProfile]
    @Query private var settingsList: [AppSettingsModel]

    @State private var shareItems: [Any] = []
    @State private var showShare = false
    @State private var exportNote: String?

    private var report: QuarterReport {
        IFTACalculator.buildReport(
            quarter: session.selectedQuarter,
            mileage: mileage,
            fuel: fuel,
            rates: rates
        )
    }

    private var quarterMileage: [MileageEntry] {
        mileage.filter { session.selectedQuarter.contains($0.date) }
    }

    private var quarterFuel: [FuelEntry] {
        fuel.filter { session.selectedQuarter.contains($0.date) }
    }

    var body: some View {
        @Bindable var session = session
        NavigationStack {
            List {
                Section {
                    QuarterPickerView(selection: $session.selectedQuarter)
                }

                Section(String(localized: "report.summary")) {
                    LabeledContent(String(localized: "home.total.miles"), value: String(format: "%.1f", report.totalMiles))
                    LabeledContent(String(localized: "home.total.gallons"), value: String(format: "%.2f", report.totalGallons))
                    LabeledContent(
                        String(localized: "report.fleet.mpg"),
                        value: report.fleetMPG.map { String(format: "%.2f", $0) } ?? "—"
                    )
                    LabeledContent(String(localized: "home.net.tax"), value: String(format: "$%.2f", report.netTax))
                        .font(.body.weight(.semibold))
                }

                if !report.hasData {
                    Section {
                        Text(String(localized: "report.empty"))
                            .foregroundStyle(.secondary)
                            .frame(minHeight: 64, alignment: .leading)
                    }
                } else {
                    Section(String(localized: "report.byJurisdiction")) {
                        ForEach(report.rows) { row in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(row.jurisdictionCode)
                                    .font(.title3.weight(.bold))
                                Text(
                                    String(
                                        format: String(localized: "report.row.detail"),
                                        row.miles,
                                        row.gallonsPurchased,
                                        row.taxableGallons,
                                        row.netTaxableGallons
                                    )
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                Text(
                                    String(
                                        format: String(localized: "report.row.tax"),
                                        row.taxOwed,
                                        row.combinedRate
                                    )
                                )
                                .font(.subheadline.weight(.semibold))
                                .monospacedDigit()
                            }
                            .padding(.vertical, 8)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }

                Section(String(localized: "report.export.section")) {
                    Button {
                        exportPDF()
                    } label: {
                        Label(String(localized: "report.export.pdf"), systemImage: "doc.richtext")
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    }
                    .disabled(!report.hasData)

                    Button {
                        exportSummaryCSV()
                    } label: {
                        Label(String(localized: "report.export.csv"), systemImage: "tablecells")
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    }
                    .disabled(!report.hasData)

                    Button {
                        exportDetailCSVs()
                    } label: {
                        Label(String(localized: "report.export.csv.detail"), systemImage: "doc.on.doc")
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                    }
                    .disabled(!report.hasData)

                    if let exportNote {
                        Text(exportNote)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Text(String(localized: "report.disclaimer"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(String(localized: "report.title"))
            .sheet(isPresented: $showShare) {
                ShareSheet(items: shareItems)
            }
        }
    }

    private func exportPDF() {
        let vehicle = vehicles.first?.name ?? "Truck"
        let ratesLabel = settingsList.first?.ratesLabel ?? SeedDataService.seedRatesLabel
        let data = PDFExportService.makePDF(
            report: report,
            vehicleName: vehicle,
            ratesLabel: ratesLabel,
            languageCode: session.effectiveLanguageCode
        )
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("IFTA-\(report.quarter.label).pdf")
        do {
            try data.write(to: url)
            shareItems = [url]
            exportNote = String(localized: "export.ready.pdf")
            showShare = true
        } catch {
            exportNote = String(localized: "export.failed")
        }
    }

    private func exportSummaryCSV() {
        let csv = CSVExportService.makeSummaryCSV(report: report)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("IFTA-\(report.quarter.label)-summary.csv")
        do {
            try csv.data(using: .utf8)?.write(to: url)
            shareItems = [url]
            exportNote = String(localized: "export.ready.csv")
            showShare = true
        } catch {
            exportNote = String(localized: "export.failed")
        }
    }

    private func exportDetailCSVs() {
        let milesURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("IFTA-\(report.quarter.label)-miles.csv")
        let fuelURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("IFTA-\(report.quarter.label)-fuel.csv")
        let summaryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("IFTA-\(report.quarter.label)-summary.csv")
        do {
            try CSVExportService.makeMileageCSV(quarterMileage).data(using: .utf8)?.write(to: milesURL)
            try CSVExportService.makeFuelCSV(quarterFuel).data(using: .utf8)?.write(to: fuelURL)
            try CSVExportService.makeSummaryCSV(report: report).data(using: .utf8)?.write(to: summaryURL)
            shareItems = [summaryURL, milesURL, fuelURL]
            exportNote = String(localized: "export.ready.csv.detail")
            showShare = true
        } catch {
            exportNote = String(localized: "export.failed")
        }
    }
}
