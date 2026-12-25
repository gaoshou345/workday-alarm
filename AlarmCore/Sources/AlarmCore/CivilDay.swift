import Foundation

/// A calendar day without time-of-day or timezone ambiguity.
public struct CivilDay: Hashable, Comparable, Codable, CustomStringConvertible, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public init(_ year: Int, _ month: Int, _ day: Int) {
        self.init(year: year, month: month, day: day)
    }

    public init(date: Date, calendar: Calendar = .current) {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: comps.year ?? 1970, month: comps.month ?? 1, day: comps.day ?? 1)
    }

    public func date(in calendar: Calendar = .current) -> Date {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = 12
        return calendar.date(from: comps) ?? Date(timeIntervalSince1970: 0)
    }

    public static func < (lhs: CivilDay, rhs: CivilDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// ISO weekday: Monday = 1 ... Sunday = 7.
    public var isoWeekday: Int {
        var y = year
        var m = month
        if m < 3 {
            m += 12
            y -= 1
        }
        let k = y % 100
        let j = y / 100
        // Zeller's congruence: 0 = Saturday, 1 = Sunday, ... 6 = Friday
        let h = (day + (13 * (m + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7
        return ((h + 5) % 7) + 1
    }

    /// Calendar weekday: Sunday = 1 ... Saturday = 7.
    public var calendarWeekday: Int {
        isoWeekday % 7 + 1
    }

    public var mondayOfWeek: CivilDay {
        adding(days: -(isoWeekday - 1))
    }

    public func adding(days: Int) -> CivilDay {
        let cal = CivilDay.utcCalendar
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = 12
        guard let base = cal.date(from: comps),
              let shifted = cal.date(byAdding: .day, value: days, to: base) else {
            return self
        }
        return CivilDay(date: shifted, calendar: cal)
    }

    private static let utcCalendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return cal
    }()
}
