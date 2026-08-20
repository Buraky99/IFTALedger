import Foundation

struct Jurisdiction: Identifiable, Hashable {
    let code: String
    let nameEN: String
    let nameTR: String
    let country: String

    var id: String { code }

    func localizedName(languageCode: String) -> String {
        languageCode.hasPrefix("tr") ? nameTR : nameEN
    }
}

enum JurisdictionCatalog {
    static let all: [Jurisdiction] = [
        // US IFTA states (contiguous + common IFTA set; AK/HI typically not IFTA)
        .init(code: "AL", nameEN: "Alabama", nameTR: "Alabama", country: "US"),
        .init(code: "AR", nameEN: "Arkansas", nameTR: "Arkansas", country: "US"),
        .init(code: "AZ", nameEN: "Arizona", nameTR: "Arizona", country: "US"),
        .init(code: "CA", nameEN: "California", nameTR: "Kaliforniya", country: "US"),
        .init(code: "CO", nameEN: "Colorado", nameTR: "Colorado", country: "US"),
        .init(code: "CT", nameEN: "Connecticut", nameTR: "Connecticut", country: "US"),
        .init(code: "DE", nameEN: "Delaware", nameTR: "Delaware", country: "US"),
        .init(code: "FL", nameEN: "Florida", nameTR: "Florida", country: "US"),
        .init(code: "GA", nameEN: "Georgia", nameTR: "Georgia", country: "US"),
        .init(code: "IA", nameEN: "Iowa", nameTR: "Iowa", country: "US"),
        .init(code: "ID", nameEN: "Idaho", nameTR: "Idaho", country: "US"),
        .init(code: "IL", nameEN: "Illinois", nameTR: "Illinois", country: "US"),
        .init(code: "IN", nameEN: "Indiana", nameTR: "Indiana", country: "US"),
        .init(code: "KS", nameEN: "Kansas", nameTR: "Kansas", country: "US"),
        .init(code: "KY", nameEN: "Kentucky", nameTR: "Kentucky", country: "US"),
        .init(code: "LA", nameEN: "Louisiana", nameTR: "Louisiana", country: "US"),
        .init(code: "MA", nameEN: "Massachusetts", nameTR: "Massachusetts", country: "US"),
        .init(code: "MD", nameEN: "Maryland", nameTR: "Maryland", country: "US"),
        .init(code: "ME", nameEN: "Maine", nameTR: "Maine", country: "US"),
        .init(code: "MI", nameEN: "Michigan", nameTR: "Michigan", country: "US"),
        .init(code: "MN", nameEN: "Minnesota", nameTR: "Minnesota", country: "US"),
        .init(code: "MO", nameEN: "Missouri", nameTR: "Missouri", country: "US"),
        .init(code: "MS", nameEN: "Mississippi", nameTR: "Mississippi", country: "US"),
        .init(code: "MT", nameEN: "Montana", nameTR: "Montana", country: "US"),
        .init(code: "NC", nameEN: "North Carolina", nameTR: "Kuzey Carolina", country: "US"),
        .init(code: "ND", nameEN: "North Dakota", nameTR: "Kuzey Dakota", country: "US"),
        .init(code: "NE", nameEN: "Nebraska", nameTR: "Nebraska", country: "US"),
        .init(code: "NH", nameEN: "New Hampshire", nameTR: "New Hampshire", country: "US"),
        .init(code: "NJ", nameEN: "New Jersey", nameTR: "New Jersey", country: "US"),
        .init(code: "NM", nameEN: "New Mexico", nameTR: "New Mexico", country: "US"),
        .init(code: "NV", nameEN: "Nevada", nameTR: "Nevada", country: "US"),
        .init(code: "NY", nameEN: "New York", nameTR: "New York", country: "US"),
        .init(code: "OH", nameEN: "Ohio", nameTR: "Ohio", country: "US"),
        .init(code: "OK", nameEN: "Oklahoma", nameTR: "Oklahoma", country: "US"),
        .init(code: "OR", nameEN: "Oregon", nameTR: "Oregon", country: "US"),
        .init(code: "PA", nameEN: "Pennsylvania", nameTR: "Pennsylvania", country: "US"),
        .init(code: "RI", nameEN: "Rhode Island", nameTR: "Rhode Island", country: "US"),
        .init(code: "SC", nameEN: "South Carolina", nameTR: "Güney Carolina", country: "US"),
        .init(code: "SD", nameEN: "South Dakota", nameTR: "Güney Dakota", country: "US"),
        .init(code: "TN", nameEN: "Tennessee", nameTR: "Tennessee", country: "US"),
        .init(code: "TX", nameEN: "Texas", nameTR: "Texas", country: "US"),
        .init(code: "UT", nameEN: "Utah", nameTR: "Utah", country: "US"),
        .init(code: "VA", nameEN: "Virginia", nameTR: "Virginia", country: "US"),
        .init(code: "VT", nameEN: "Vermont", nameTR: "Vermont", country: "US"),
        .init(code: "WA", nameEN: "Washington", nameTR: "Washington", country: "US"),
        .init(code: "WI", nameEN: "Wisconsin", nameTR: "Wisconsin", country: "US"),
        .init(code: "WV", nameEN: "West Virginia", nameTR: "Batı Virginia", country: "US"),
        .init(code: "WY", nameEN: "Wyoming", nameTR: "Wyoming", country: "US"),
        // Canadian provinces commonly in IFTA
        .init(code: "AB", nameEN: "Alberta", nameTR: "Alberta", country: "CA"),
        .init(code: "BC", nameEN: "British Columbia", nameTR: "British Columbia", country: "CA"),
        .init(code: "MB", nameEN: "Manitoba", nameTR: "Manitoba", country: "CA"),
        .init(code: "NB", nameEN: "New Brunswick", nameTR: "New Brunswick", country: "CA"),
        .init(code: "NL", nameEN: "Newfoundland and Labrador", nameTR: "Newfoundland ve Labrador", country: "CA"),
        .init(code: "NS", nameEN: "Nova Scotia", nameTR: "Nova Scotia", country: "CA"),
        .init(code: "ON", nameEN: "Ontario", nameTR: "Ontario", country: "CA"),
        .init(code: "PE", nameEN: "Prince Edward Island", nameTR: "Prince Edward Adası", country: "CA"),
        .init(code: "QC", nameEN: "Quebec", nameTR: "Quebec", country: "CA"),
        .init(code: "SK", nameEN: "Saskatchewan", nameTR: "Saskatchewan", country: "CA")
    ]

    static func jurisdiction(code: String) -> Jurisdiction? {
        all.first { $0.code == code }
    }

    static func displayName(code: String, languageCode: String) -> String {
        jurisdiction(code: code)?.localizedName(languageCode: languageCode) ?? code
    }
}
