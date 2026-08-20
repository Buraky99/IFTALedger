import SwiftUI
import SwiftData

struct FuelListView: View {
    @Environment(AppSession.self) private var session
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FuelEntry.date, order: .reverse) private var allEntries: [FuelEntry]
    @Binding var showAdd: Bool
    @State private var editingID: UUID?

    private var entries: [FuelEntry] {
        allEntries.filter { session.selectedQuarter.contains($0.date) }
    }

    private var editingEntry: FuelEntry? {
        allEntries.first { $0.id == editingID }
    }

    var body: some View {
        @Bindable var session = session
        NavigationStack {
            List {
                Section {
                    QuarterPickerView(selection: $session.selectedQuarter)
                }
                if entries.isEmpty {
                    ContentUnavailableView(
                        String(localized: "empty.fuel"),
                        systemImage: "fuelpump",
                        description: Text(String(localized: "fuel.add"))
                    )
                    .listRowBackground(Color.clear)
                    .frame(minHeight: 180)
                } else {
                    ForEach(entries, id: \.id) { entry in
                        Button {
                            editingID = entry.id
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(entry.jurisdictionCode)
                                        .font(.title3.weight(.bold))
                                    Spacer()
                                    Text(String(format: String(localized: "format.gallons"), entry.gallons))
                                        .font(.title3.weight(.semibold))
                                        .monospacedDigit()
                                }
                                Text(entry.date, style: .date)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(String(localized: String.LocalizationValue(entry.fuelType.localizationKey)))
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .foregroundStyle(.primary)
                    }
                    .onDelete(perform: delete)
                }
            }
            .navigationTitle(String(localized: "fuel.title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(String(localized: "fuel.add"))
                }
            }
            .sheet(isPresented: $showAdd) {
                FuelEditorView(entry: nil)
            }
            .sheet(isPresented: Binding(
                get: { editingID != nil },
                set: { if !$0 { editingID = nil } }
            )) {
                if let editingEntry {
                    FuelEditorView(entry: editingEntry)
                }
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }
        try? modelContext.save()
    }
}

struct FuelEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppSession.self) private var session

    let entry: FuelEntry?

    @State private var date = Date()
    @State private var code = "TX"
    @State private var gallonsText = ""
    @State private var priceText = ""
    @State private var totalText = ""
    @State private var fuelType: FuelType = .diesel
    @State private var vendor = ""
    @State private var notes = ""
    @State private var validationMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                if let validationMessage {
                    Section {
                        ValidationBanner(message: validationMessage)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
                Section {
                    DatePicker(String(localized: "field.date"), selection: $date, displayedComponents: .date)
                        .frame(minHeight: 48)
                    JurisdictionPicker(code: $code, languageCode: session.effectiveLanguageCode)
                    TextField(String(localized: "field.gallons"), text: $gallonsText)
                        .keyboardType(.decimalPad)
                        .font(.title)
                        .frame(minHeight: 52)
                    Picker(String(localized: "field.fuel.type"), selection: $fuelType) {
                        ForEach(FuelType.allCases) { type in
                            Text(String(localized: String.LocalizationValue(type.localizationKey))).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(minHeight: 48)
                }
                Section {
                    TextField(String(localized: "field.price"), text: $priceText)
                        .keyboardType(.decimalPad)
                        .frame(minHeight: 48)
                    TextField(String(localized: "field.total"), text: $totalText)
                        .keyboardType(.decimalPad)
                        .frame(minHeight: 48)
                    TextField(String(localized: "field.vendor"), text: $vendor)
                        .frame(minHeight: 48)
                    TextField(String(localized: "field.notes"), text: $notes, axis: .vertical)
                        .frame(minHeight: 64)
                }
            }
            .navigationTitle(entry == nil ? String(localized: "fuel.add") : String(localized: "action.edit"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "action.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "action.save")) { save() }
                        .fontWeight(.bold)
                }
            }
            .onAppear {
                if let entry {
                    date = entry.date
                    code = entry.jurisdictionCode
                    gallonsText = String(format: "%g", entry.gallons)
                    priceText = entry.pricePerGallon.map { String(format: "%g", $0) } ?? ""
                    totalText = entry.totalAmount.map { String(format: "%g", $0) } ?? ""
                    fuelType = entry.fuelType
                    vendor = entry.vendor
                    notes = entry.notes
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(String(localized: "action.save")) { save() }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding()
                    .background(.bar)
            }
        }
    }

    private func save() {
        guard let gallons = Double(gallonsText.replacingOccurrences(of: ",", with: ".")), gallons > 0 else {
            validationMessage = String(localized: "validation.gallons")
            return
        }
        validationMessage = nil
        let price = Double(priceText.replacingOccurrences(of: ",", with: "."))
        var total = Double(totalText.replacingOccurrences(of: ",", with: "."))
        if total == nil, let price {
            total = price * gallons
        }
        if let entry {
            entry.date = date
            entry.jurisdictionCode = code
            entry.gallons = gallons
            entry.pricePerGallon = price
            entry.totalAmount = total
            entry.fuelType = fuelType
            entry.vendor = vendor
            entry.notes = notes
            entry.updatedAt = .now
        } else {
            modelContext.insert(
                FuelEntry(
                    date: date,
                    jurisdictionCode: code,
                    gallons: gallons,
                    pricePerGallon: price,
                    totalAmount: total,
                    fuelType: fuelType,
                    vendor: vendor,
                    notes: notes
                )
            )
        }
        try? modelContext.save()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        dismiss()
    }
}
