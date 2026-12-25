import Foundation

/// 大周 (two-day weekend) / 小周 (one-day weekend, Saturday works).
public enum WeekParity: String, Sendable {
    case big
    case small

    public var displayName: String {
        switch self {
        case .big: return "大周"
        case .small: return "小周"
        }
    }

    mutating func flip() {
        self = self == .big ? .small : .big
    }
}

public enum DayKind: String, Sendable {
    case workday
    case weekend
    case holiday
    case makeUpWorkday

    public var displayName: String {
        switch self {
        case .workday: return "工作日"
        case .weekend: return "周末休息"
        case .holiday: return "法定节假日"
        case .makeUpWorkday: return "调休上班"
        }
    }
}

/// Workday rules:
/// - Weeks run Monday–Sunday. The week of 2026-12-14 is 大周 (base).
/// - A "special week" is any week containing a statutory holiday OR a make-up workday.
///   Special weeks do not advance the 大/小 alternation (递延): the next week takes the
///   parity the special week would have had, and the alternation continues from there.
/// - Day precedence: holiday -> rest; make-up workday -> work; Mon–Fri -> work;
///   Saturday -> rest in 大周, work in 小周; Sunday -> rest.
public struct WorkdayCalculator: Sendable {
    public static let baseWeekStart = CivilDay(2026, 12, 14)

    public let holidays: Set<CivilDay>
    public let makeUpWorkdays: Set<CivilDay>

    public init(
        holidays: Set<CivilDay> = HolidayData.holidays,
        makeUpWorkdays: Set<CivilDay> = HolidayData.makeUpWorkdays
    ) {
        self.holidays = holidays
        self.makeUpWorkdays = makeUpWorkdays
    }

    public func isSpecialWeek(_ monday: CivilDay) -> Bool {
        for offset in 0..<7 {
            let day = monday.adding(days: offset)
            if holidays.contains(day) || makeUpWorkdays.contains(day) { return true }
        }
        return false
    }

    public func parity(ofWeekContaining day: CivilDay) -> WeekParity {
        let target = day.mondayOfWeek
        var current = Self.baseWeekStart
        var parity = WeekParity.big
        while current < target {
            if !isSpecialWeek(current) { parity.flip() }
            current = current.adding(days: 7)
        }
        while current > target {
            let previous = current.adding(days: -7)
            if !isSpecialWeek(previous) { parity.flip() }
            current = previous
        }
        return parity
    }

    public func kind(of day: CivilDay) -> DayKind {
        if holidays.contains(day) { return .holiday }
        if makeUpWorkdays.contains(day) { return .makeUpWorkday }
        switch day.isoWeekday {
        case 1...5:
            return .workday
        case 6:
            return parity(ofWeekContaining: day) == .big ? .weekend : .workday
        default:
            return .weekend
        }
    }

    public func isWorkday(_ day: CivilDay) -> Bool {
        switch kind(of: day) {
        case .workday, .makeUpWorkday: return true
        case .weekend, .holiday: return false
        }
    }
}
