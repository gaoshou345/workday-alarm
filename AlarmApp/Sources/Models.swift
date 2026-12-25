import Foundation

struct Alarm: Identifiable, Codable, Equatable {
    var id = UUID()
    var hour: Int
    var minute: Int
    var isEnabled = true
    var repeatRule = RepeatRule.workdays
    var label = ""
    var soundID = AlarmSound.defaultID
    var snoozeEnabled = true

    init(
        id: UUID = UUID(),
        hour: Int,
        minute: Int,
        isEnabled: Bool = true,
        repeatRule: RepeatRule = .workdays,
        label: String = "",
        soundID: String = AlarmSound.defaultID,
        snoozeEnabled: Bool = true
    ) {
        self.id = id
        self.hour = hour
        self.minute = minute
        self.isEnabled = isEnabled
        self.repeatRule = repeatRule
        self.label = label
        self.soundID = soundID
        self.snoozeEnabled = snoozeEnabled
    }

    var subtitle: String {
        label.isEmpty ? repeatRule.summary : "\(repeatRule.summary)，\(label)"
    }

    var displayDate: Date {
        Calendar.current.date(
            from: DateComponents(year: 2000, month: 1, day: 1, hour: hour, minute: minute)
        ) ?? Date()
    }

    var timeText: String {
        Self.timeFormatter.string(from: displayDate)
    }

    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = DateFormatter.dateFormat(
            fromTemplate: "j:mm",
            options: 0,
            locale: Locale.current
        ) ?? "HH:mm"
        return formatter
    }()

    /// Calendar weekday name: 1 = Sunday ... 7 = Saturday.
    static func weekdayName(_ weekday: Int) -> String {
        switch weekday {
        case 1: return "周日"
        case 2: return "周一"
        case 3: return "周二"
        case 4: return "周三"
        case 5: return "周四"
        case 6: return "周五"
        case 7: return "周六"
        default: return ""
        }
    }
}

struct RepeatRule: Codable, Equatable, Hashable {
    enum Kind: String, Codable {
        case workdays
        case everyday
        case custom
    }

    var kind: Kind
    /// Calendar weekday numbers: 1 = Sunday ... 7 = Saturday.
    var weekdays: Set<Int>

    static let workdays = RepeatRule(kind: .workdays, weekdays: [])
    static let everyday = RepeatRule(kind: .everyday, weekdays: [])

    static func custom(_ weekdays: Set<Int>) -> RepeatRule {
        RepeatRule(kind: .custom, weekdays: weekdays)
    }

    func matches(_ day: CivilDay, calculator: WorkdayCalculator) -> Bool {
        switch kind {
        case .workdays:
            return calculator.isWorkday(day)
        case .everyday:
            return true
        case .custom:
            return weekdays.contains(day.calendarWeekday)
        }
    }

    var summary: String {
        switch kind {
        case .workdays:
            return "工作日"
        case .everyday:
            return "每天"
        case .custom:
            let ordered = [2, 3, 4, 5, 6, 7, 1].filter { weekdays.contains($0) }
            if ordered.isEmpty { return "永不" }
            if ordered.count == 7 { return "每天" }
            return ordered.map { Alarm.weekdayName($0) }.joined(separator: "、")
        }
    }
}

struct AlarmSound: Identifiable {
    let id: String
    let name: String

    static let defaultID = "default"

    static let all: [AlarmSound] = [
        AlarmSound(id: defaultID, name: "默认铃声"),
        AlarmSound(id: "chime.wav", name: "晨曦"),
        AlarmSound(id: "radar.wav", name: "雷达"),
        AlarmSound(id: "classic.wav", name: "经典"),
    ]

    static func name(for id: String) -> String {
        all.first { $0.id == id }?.name ?? "默认铃声"
    }
}
