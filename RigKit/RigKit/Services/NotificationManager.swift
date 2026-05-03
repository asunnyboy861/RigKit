import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Notification auth error: \(error)")
            }
        }
    }

    func scheduleOverdueReminder(for invoice: Invoice) {
        let content = UNMutableNotificationContent()
        content.title = "Invoice Overdue"
        content.body = "Invoice \(invoice.number) is overdue. Amount: \(String(format: "$%.2f", invoice.total))"
        content.sound = .default
        content.badge = NSNumber(value: 1)

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day], from: invoice.dueDate),
            repeats: false
        )

        let request = UNNotificationRequest(identifier: invoice.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Notification schedule error: \(error)")
            }
        }
    }

    func cancelReminder(for invoice: Invoice) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [invoice.id.uuidString])
    }

    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
}
