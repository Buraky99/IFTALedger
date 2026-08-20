import SwiftUI
import SwiftData

struct MilesListView: View {
    @Environment(AppSession.self) private var session
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MileageEntry.date, order: .reverse) private var allEntries: [MileageEntry]
    @Binding var showAdd: Bool
    @State private var editing: MileageEntry?

    private var entries: [MileageEntry] {
        allEntries.filter { session.selectedQuarter.contains($0.date) }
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
                        String(localized: "empty.miles"),
                        systemImage: "road.lanes",
                        description: Text(String(localized: "miles.add"))
                    )
                    .listRowBackground(Color.clear)
                    .frame(minHeight: 180)
                } else {
                    ForEach(entries, id: \.id) { entry in
                        Button {
                            editing = entry
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(entry.jurisdictionCode)
                                        .font(.title3.weight(.bold))
                                    Spacer()
                                    Text(String(format: String(localized: "format.miles"), entry.miles))
                                        .font(.title3.weight(.semibold))
                                        .monospacedDigit()
                                }
                                Text(entry.date, style: .date)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                if !entry.notes.isEmpty {
                                    Text(entry.notes)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .foregroundStyle(.primary)
                        .accessibilityHint(String(localized: "action.edit"))
                    }
                    .onDelete(perform: delete)
                }
            }
            .navigationTitle(String(localized: "miles.title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(String(localized: "miles.add"))
                }
            }
            .sheet(isPresented: $showAdd) {
                MileageEditorView(entry: nil)
            }
            .sheet(isPresented: Binding(
                get: { editing != nil },
                set: { if !$0 { editing = nil } }
            )) {
                if let editing {
                    MileageEditorView(entry: editing)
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

struct MileageEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppSession.self) private var session

    let entry: MileageEntry?

    @State private var date = Date()
    @State private var code = "TX"
    @State private var milesText = ""
    @State private var odoStart = ""
    @State private var odoEnd = ""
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
                    TextField(String(localized: "field.miles"), text: $milesText)
                        .keyboardType(.decimalPad)
                        .font(.title)
                        .frame(minHeight: 52)
                }
                Section {
                    TextField(String(localized: "field.odometer.start"), text: $odoStart)
                        .keyboardType(.decimalPad)
                        .frame(minHeight: 48)
                    TextField(String(localized: "field.odometer.end"), text: $odoEnd)
                        .keyboardType(.decimalPad)
                        .frame(minHeight: 48)
                    TextField(String(localized: "field.notes"), text: $notes, axis: .vertical)
                        .frame(minHeight: 64)
                }
            }
            .navigationTitle(entry == nil ? String(localized: "miles.add") : String(localized: "action.edit"))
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
                    milesText = String(format: "%g", entry.miles)
                    odoStart = entry.odometerStart.map { String(format: "%g", $0) } ?? ""
                    odoEnd = entry.odometerEnd.map { String(format: "%g", $0) } ?? ""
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
        .presentationDetents([.large])
        .interactiveDismissDisabled(false)
    }

    private func save() {
        guard let miles = Double(milesText.replacingOccurrences(of: ",", with: ".")), miles > 0 else {
            validationMessage = String(localized: "validation.miles")
            return
        }
        validationMessage = nil
        if let entry {
            entry.date = date
            entry.jurisdictionCode = code
            entry.miles = miles
            entry.odometerStart = Double(odoStart.replacingOccurrences(of: ",", with: "."))
            entry.odometerEnd = Double(odoEnd.replacingOccurrences(of: ",", with: "."))
            entry.notes = notes
            entry.updatedAt = .now
        } else {
            modelContext.insert(
                MileageEntry(
                    date: date,
                    jurisdictionCode: code,
                    miles: miles,
                    odometerStart: Double(odoStart.replacingOccurrences(of: ",", with: ".")),
                    odometerEnd: Double(odoEnd.replacingOccurrences(of: ",", with: ".")),
                    notes: notes
                )
            )
        }
        try? modelContext.save()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        dismiss()
    }
}
