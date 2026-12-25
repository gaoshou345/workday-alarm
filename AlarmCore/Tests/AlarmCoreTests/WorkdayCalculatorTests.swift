import XCTest
@testable import AlarmCore

final class WorkdayCalculatorTests: XCTestCase {
    private let calc = WorkdayCalculator()

    func testCivilDayWeekdays() {
        XCTAssertEqual(CivilDay(2026, 12, 14).isoWeekday, 1)   // Monday
        XCTAssertEqual(CivilDay(2026, 12, 19).isoWeekday, 6)   // Saturday
        XCTAssertEqual(CivilDay(2026, 12, 20).isoWeekday, 7)   // Sunday
        XCTAssertEqual(CivilDay(2027, 1, 1).isoWeekday, 5)     // Friday
        XCTAssertEqual(CivilDay(2027, 2, 5).isoWeekday, 5)     // Friday
        XCTAssertEqual(CivilDay(2027, 1, 31).isoWeekday, 7)    // Sunday
    }

    func testBaseWeekIsBig() {
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2026, 12, 14)), .big)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2026, 12, 20)), .big)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 12, 18)), .workday)  // Friday
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 12, 19)), .weekend)  // Saturday off
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 12, 20)), .weekend)  // Sunday off
    }

    func testSmallWeekSaturdayWorks() {
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2026, 12, 21)), .small)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 12, 25)), .workday)  // Friday
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 12, 26)), .workday)  // Saturday works
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 12, 27)), .weekend)  // Sunday off
    }

    func testHolidayWeekDefersParity() {
        // Week of 12/28 contains New Year holiday -> special, does not consume a slot.
        XCTAssertTrue(calc.isSpecialWeek(CivilDay(2026, 12, 28)))
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 1)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 2)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 3)), .holiday)
        // 1/4 week takes the deferred 大周.
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 1, 4)), .big)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 9)), .weekend)     // Saturday off in big week
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 1, 11)), .small)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 16)), .workday)    // Saturday works in small week
    }

    func testMakeUpWorkdayIsWorkdayAndDefers() {
        // Week of 1/25 contains the 1/31 make-up workday -> special.
        XCTAssertTrue(calc.isSpecialWeek(CivilDay(2027, 1, 25)))
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 30)), .workday)        // small-week Saturday
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 1, 31)), .makeUpWorkday)  // Sunday works
        // Spring Festival weeks (2/1, 2/8) are special too; 2/15 resumes with the deferred 小周.
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 2, 5)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 2, 13)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 2, 14)), .makeUpWorkday)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 2, 15)), .small)
        XCTAssertEqual(calc.kind(of: CivilDay(2027, 2, 20)), .workday)  // Saturday works in small week
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 2, 22)), .big)
    }

    func testLongChainThrough2027() {
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 4, 12)), .small)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 4, 19)), .big)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 5, 10)), .small)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 6, 14)), .small)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 10, 11)), .big)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 10, 18)), .small)
        // No-data fallback: 2028 keeps alternating as ordinary weeks.
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 10, 25)), .big)
        XCTAssertEqual(calc.parity(ofWeekContaining: CivilDay(2027, 11, 1)), .small)
    }

    func test2026HolidaysAndMakeUpDays() {
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 1, 1)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 1, 4)), .makeUpWorkday)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 2, 14)), .makeUpWorkday)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 2, 15)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 2, 28)), .makeUpWorkday)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 10, 1)), .holiday)
        XCTAssertEqual(calc.kind(of: CivilDay(2026, 10, 10)), .makeUpWorkday)
    }

    func testParityIsConsistentAcrossWeekdays() {
        // Every day in the same Mon–Sun week reports the same parity.
        let monday = CivilDay(2027, 3, 8)
        for offset in 0..<7 {
            XCTAssertEqual(calc.parity(ofWeekContaining: monday.adding(days: offset)), .big)
        }
    }
}
