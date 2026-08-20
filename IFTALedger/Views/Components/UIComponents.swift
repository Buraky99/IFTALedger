import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var disabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(.white)
            .background(disabled ? Color.gray.opacity(0.55) : Color.accentColor)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .accessibilityAddTraits(.isButton)
    }
}

struct LargeRowButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 64)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderedProminent)
        .tint(.accentColor)
    }
}

struct QuarterPickerView: View {
    @Binding var selection: QuarterSelection

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(String(localized: "quarter.selector"))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Picker(String(localized: "quarter.selector"), selection: $selection.year) {
                    ForEach(QuarterHelper.years(), id: \.self) { year in
                        Text(String(year)).tag(year)
                    }
                }
                .pickerStyle(.menu)
                .frame(minHeight: 48)

                Picker("Q", selection: $selection.quarter) {
                    ForEach(1...4, id: \.self) { q in
                        Text("Q\(q)").tag(q)
                    }
                }
                .pickerStyle(.segmented)
                .frame(minHeight: 48)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.bold))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
        .padding(16)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct JurisdictionPicker: View {
    @Binding var code: String
    let languageCode: String
    @State private var query = ""

    private var filtered: [Jurisdiction] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return JurisdictionCatalog.all }
        return JurisdictionCatalog.all.filter {
            $0.code.localizedCaseInsensitiveContains(q)
                || $0.nameEN.localizedCaseInsensitiveContains(q)
                || $0.nameTR.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "field.jurisdiction"))
                .font(.subheadline.weight(.semibold))
            TextField(String(localized: "jurisdiction.search"), text: $query)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .padding(12)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                .frame(minHeight: 48)

            Picker(String(localized: "field.jurisdiction"), selection: $code) {
                ForEach(filtered) { j in
                    Text("\(j.code) — \(j.localizedName(languageCode: languageCode))")
                        .tag(j.code)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)

            if filtered.isEmpty {
                Text(String(localized: "jurisdiction.none"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if !filtered.contains(where: { $0.code == code }), let first = filtered.first {
                Color.clear
                    .frame(height: 0)
                    .onAppear { code = first.code }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ValidationBanner: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.red.opacity(0.9), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityLabel(message)
    }
}
