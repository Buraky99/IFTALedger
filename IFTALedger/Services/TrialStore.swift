import Foundation
import SwiftUI

/// Free trial is stored in UserDefaults (not SwiftData) to avoid schema migration crashes.
/// Wall-clock expiry so keeping the app in background forever cannot extend the trial.
@MainActor
@Observable
final class TrialStore {
    static let shared = TrialStore()

    /// Production: 24 hours. DEBUG: 2 minutes so expiry can be tested quickly.
    static var trialDuration: TimeInterval {
#if DEBUG
        return 60 * 2
#else
        return 60 * 60 * 24
#endif
    }
    private let consumedKey = "iftledger.trial.consumed"
    private let expiresKey = "iftledger.trial.expiresAt"

    private(set) var hasConsumedFreeTrial: Bool
    private(set) var trialExpiresAt: Date?

    init() {
        hasConsumedFreeTrial = UserDefaults.standard.bool(forKey: consumedKey)
        let ts = UserDefaults.standard.double(forKey: expiresKey)
        trialExpiresAt = ts > 0 ? Date(timeIntervalSince1970: ts) : nil
    }

    var isTrialActive: Bool {
        guard let trialExpiresAt else { return false }
        return Date() < trialExpiresAt
    }

    var remainingTrialTime: TimeInterval {
        guard let trialExpiresAt else { return 0 }
        return max(0, trialExpiresAt.timeIntervalSinceNow)
    }

    var remainingTrialHoursText: String {
#if DEBUG
        let minutes = max(Int(ceil(remainingTrialTime / 60)), 0)
        return "\(minutes) min"
#else
        let hours = max(Int(ceil(remainingTrialTime / 3600)), 0)
        return "\(hours)h"
#endif
    }

    @discardableResult
    func startTrialIfAvailable() -> Bool {
        guard !hasConsumedFreeTrial else { return false }
        let expires = Date().addingTimeInterval(Self.trialDuration)
        hasConsumedFreeTrial = true
        trialExpiresAt = expires
        UserDefaults.standard.set(true, forKey: consumedKey)
        UserDefaults.standard.set(expires.timeIntervalSince1970, forKey: expiresKey)
        return true
    }

    /// Call on launch / foreground / timer so an always-open app still expires.
    func refresh() {
        hasConsumedFreeTrial = UserDefaults.standard.bool(forKey: consumedKey)
        let ts = UserDefaults.standard.double(forKey: expiresKey)
        trialExpiresAt = ts > 0 ? Date(timeIntervalSince1970: ts) : nil
        // Expired trials stay "consumed" — no second try.
        if let trialExpiresAt, Date() >= trialExpiresAt {
            // Keep consumed true; clear active window conceptually via isTrialActive.
            _ = trialExpiresAt
        }
    }

#if DEBUG
    func debugResetTrial() {
        hasConsumedFreeTrial = false
        trialExpiresAt = nil
        UserDefaults.standard.removeObject(forKey: consumedKey)
        UserDefaults.standard.removeObject(forKey: expiresKey)
    }
#endif
}
