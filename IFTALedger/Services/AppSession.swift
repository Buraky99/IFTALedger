import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case turkish = "tr"

    var id: String { rawValue }

    var localizationKey: String {
        switch self {
        case .system: return "language.system"
        case .english: return "language.english"
        case .turkish: return "language.turkish"
        }
    }

    var localeIdentifier: String? {
        switch self {
        case .system: return nil
        case .english: return "en"
        case .turkish: return "tr"
        }
    }
}

@MainActor
@Observable
final class AppSession {
    var selectedQuarter: QuarterSelection = .current()
    var language: AppLanguage = .system

    var effectiveLanguageCode: String {
        if let id = language.localeIdentifier {
            return id
        }
        return Locale.current.language.languageCode?.identifier ?? "en"
    }

    var locale: Locale {
        if let id = language.localeIdentifier {
            return Locale(identifier: id)
        }
        return .current
    }
}

enum L10n {
    static func t(_ key: String.LocalizationValue, locale: Locale) -> String {
        String(localized: key, locale: locale)
    }
}
