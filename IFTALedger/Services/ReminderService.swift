import Foundation
import UserNotifications

enum ReminderService {
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleDeadlines(for quarter: QuarterSelection, enabled: Bool) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [
            "ifta.deadline.14",
            "ifta.deadline.3"
        ])
        guard enabled else { return }

        let deadline = quarter.filingDeadline
        await schedule(id: "ifta.deadline.14", deadline: deadline, daysBefore: 14)
        await schedule(id: "ifta.deadline.3", deadline: deadline, daysBefore: 3)
    }

    private static func schedule(id: String, deadline: Date, daysBefore: Int) async {
        guard let fireDate = Calendar.current.date(byAdding: .day, value: -daysBefore, to: deadline),
              fireDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = String(localized: "reminder.title")
        content.body = String(localized: "reminder.body \(daysBefore as Int)")
        content.sound = .default

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
