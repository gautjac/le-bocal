import Foundation
import UserNotifications

/// The optional gentle "slow Sunday" nudge. When enabled, schedules a calm local
/// notification each Sunday late-morning suggesting a draw. User-toggleable; off by default.
@MainActor
final class NudgeController {
    static let shared = NudgeController()

    private let identifier = "lebocal.sundayNudge"
    private init() {}

    /// Reconcile the scheduled nudge with the current setting. Requests permission lazily,
    /// only when the user turns the nudge on.
    func reconcile(enabled: Bool) {
        let center = UNUserNotificationCenter.current()
        guard enabled else {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            Log.nudge.info("Sunday nudge disabled.")
            return
        }

        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, error in
            guard let self else { return }
            if let error {
                Log.nudge.error("Notification auth failed: \(error.localizedDescription, privacy: .public)")
                return
            }
            guard granted else {
                Log.nudge.info("Notification permission declined.")
                return
            }
            Task { @MainActor in self.schedule() }
        }
    }

    private func schedule() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        let content = UNMutableNotificationContent()
        content.title = "Dimanche tranquille"
        content.body = "Le bocal a quelque chose pour toi. Pige une idée ?"
        content.sound = .default

        // Sunday (weekday 1) at 10:30, repeating.
        var components = DateComponents()
        components.weekday = 1
        components.hour = 10
        components.minute = 30

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request) { error in
            if let error {
                Log.nudge.error("Failed to schedule nudge: \(error.localizedDescription, privacy: .public)")
            } else {
                Log.nudge.info("Sunday nudge scheduled (Sun 10:30).")
            }
        }
    }
}
