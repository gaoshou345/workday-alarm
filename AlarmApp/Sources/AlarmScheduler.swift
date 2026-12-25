import Foundation
import UserNotifications

@MainActor
final class AlarmScheduler {
    static let shared = AlarmScheduler()
    static let categoryID = "workday-alarm"
    static let snoozeActionID = "snooze"
    static let snoozeMinutes = 9

    private static let identifierPrefix = "alarm-"
    /// iOS caps pending local notifications at 64; keep a safety margin.
    private let maxScheduled = 60
    private let horizonDays = 60

    private init() {}

    func setUpCategories() {
        let snooze = UNNotificationAction(
            identifier: Self.snoozeActionID,
            title: "稍后提醒（\(Self.snoozeMinutes) 分钟）",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Self.categoryID,
            actions: [snooze],
            intentIdentifiers: [],
            options: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    func requestAuthorizationIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let status = await center.notificationSettings().authorizationStatus
        switch status {
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    /// Rebuilds all pending alarm notifications for the next 60 days.
    /// Call on launch, on foreground, and after any alarm change.
    func reschedule(alarms: [Alarm]) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let ours = pending.map(\.identifier).filter { $0.hasPrefix(Self.identifierPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: ours)

        let enabled = alarms.filter(\.isEnabled)
        guard !enabled.isEmpty else { return }

        let calculator = WorkdayCalculator()
        let calendar = Calendar.current
        let now = Date()
        let today = CivilDay(date: now, calendar: calendar)

        var occurrences: [(date: Date, alarm: Alarm)] = []
        for offset in 0..<horizonDays {
            let day = today.adding(days: offset)
            for alarm in enabled where alarm.repeatRule.matches(day, calculator: calculator) {
                if let fireDate = fireDate(for: alarm, on: day, calendar: calendar), fireDate > now {
                    occurrences.append((fireDate, alarm))
                }
            }
        }
        occurrences.sort { $0.date < $1.date }

        for (index, occurrence) in occurrences.prefix(maxScheduled).enumerated() {
            let comps = calendar.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: occurrence.date
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(Self.identifierPrefix)\(occurrence.alarm.id.uuidString)-\(index)",
                content: Self.content(for: occurrence.alarm),
                trigger: trigger
            )
            try? await center.add(request)
        }
    }

    /// Schedules a one-off snooze notification reusing the delivered alarm's content.
    nonisolated static func scheduleSnooze(from content: UNNotificationContent) {
        let copy = UNMutableNotificationContent()
        copy.title = content.title
        copy.body = content.body
        copy.sound = content.sound
        copy.categoryIdentifier = categoryID
        copy.userInfo = content.userInfo

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(snoozeMinutes * 60),
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: "snooze-\(UUID().uuidString)",
            content: copy,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    private func fireDate(for alarm: Alarm, on day: CivilDay, calendar: Calendar) -> Date? {
        var comps = DateComponents()
        comps.year = day.year
        comps.month = day.month
        comps.day = day.day
        comps.hour = alarm.hour
        comps.minute = alarm.minute
        return calendar.date(from: comps)
    }

    private nonisolated static func content(for alarm: Alarm) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "闹钟"
        content.body = alarm.label.isEmpty ? "时间到了" : alarm.label
        content.sound = alarm.soundID == AlarmSound.defaultID
            ? .default
            : UNNotificationSound(named: UNNotificationSoundName(alarm.soundID))
        content.categoryIdentifier = categoryID
        content.userInfo = ["alarmID": alarm.id.uuidString]
        return content
    }
}
