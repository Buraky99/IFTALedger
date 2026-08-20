import Foundation

struct RatePack: Codable, Equatable, Identifiable {
    let id: String
    let quarter: String
    let label: String
    let source: String
    let publishedAt: String
    let disclaimer: String
    let rates: [RatePackEntry]

    var publishedDate: Date? {
        ISO8601DateFormatter().date(from: publishedAt)
    }
}

struct RatePackEntry: Codable, Equatable {
    let code: String
    let ratePerGallon: Double
    let surchargePerGallon: Double
}

enum RateApplyMode {
    case replaceAll
    case preserveUserEdits
}

enum RateUpdateError: LocalizedError {
    case invalidData
    case emptyPack
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .invalidData: return "Invalid rate pack data"
        case .emptyPack: return "Rate pack contained no rates"
        case .network(let error): return error.localizedDescription
        }
    }
}

enum RateUpdateService {
    /// Replace with your GitHub raw / CDN URL after pushing `rate-packs/current.json`.
    static var remoteURL: URL? {
        URL(string: "https://raw.githubusercontent.com/burakkocatepe/IFTALedger/main/rate-packs/current.json")
    }

    private static let appliedPackIdKey = "iftledger.rates.appliedPackId"
    private static let editedCodesKey = "iftledger.rates.editedCodes"
    private static let quarterPromptKey = "iftledger.rates.quarterPrompt"

    static var appliedPackId: String? {
        get {
            let value = UserDefaults.standard.string(forKey: appliedPackIdKey)
            return (value?.isEmpty == false) ? value : nil
        }
        set {
            UserDefaults.standard.set(newValue, forKey: appliedPackIdKey)
        }
    }

    static func markEdited(code: String) {
        var set = editedCodes()
        set.insert(code)
        UserDefaults.standard.set(Array(set), forKey: editedCodesKey)
    }

    static func clearEditedMarks() {
        UserDefaults.standard.removeObject(forKey: editedCodesKey)
    }

    static func editedCodes() -> Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: editedCodesKey) ?? [])
    }

    static func fetchBestAvailable() async throws -> (pack: RatePack, origin: String) {
        if let remoteURL {
            do {
                let pack = try await fetchRemote(remoteURL)
                return (pack, "remote")
            } catch {
                // Fall through to bundled pack.
            }
        }
        let pack = try loadBundled()
        return (pack, "bundled")
    }

    static func fetchRemote(_ url: URL) async throws -> RatePack {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw RateUpdateError.invalidData
            }
            return try decode(data)
        } catch let error as RateUpdateError {
            throw error
        } catch {
            throw RateUpdateError.network(error)
        }
    }

    static func loadBundled(name: String = "current") throws -> RatePack {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "RatePacks")
                ?? Bundle.main.url(forResource: name, withExtension: "json") else {
            throw RateUpdateError.invalidData
        }
        let data = try Data(contentsOf: url)
        return try decode(data)
    }

    static func decode(_ data: Data) throws -> RatePack {
        let pack = try JSONDecoder().decode(RatePack.self, from: data)
        guard !pack.rates.isEmpty else { throw RateUpdateError.emptyPack }
        return pack
    }

    static func isAlreadyApplied(_ pack: RatePack) -> Bool {
        appliedPackId == pack.id
    }

    /// Returns true when installed pack quarter looks behind the calendar quarter.
    static func shouldPromptForNewQuarter(now: Date = .now) -> Bool {
        let current = QuarterSelection.current(reference: now)
        let key = "\(current.year)-Q\(current.quarter)"
        if UserDefaults.standard.string(forKey: quarterPromptKey) == key {
            return false
        }
        guard let applied = appliedPackId else {
            // Fresh install still on seed — soft prompt once.
            return true
        }
        // applied id format "2026-Q2-v1"
        let appliedQuarter = applied.split(separator: "-").prefix(2).joined(separator: "-")
        return appliedQuarter != key && !applied.contains(key)
    }

    static func markQuarterPromptShown(now: Date = .now) {
        let current = QuarterSelection.current(reference: now)
        UserDefaults.standard.set("\(current.year)-Q\(current.quarter)", forKey: quarterPromptKey)
    }
}
