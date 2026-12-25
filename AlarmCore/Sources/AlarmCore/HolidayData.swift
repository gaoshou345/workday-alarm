import Foundation

/// Official Chinese statutory holiday arrangements.
/// Update once a year when the State Council publishes next year's notice; edit the lists below.
public enum HolidayData {
    /// Statutory days off (法定节假日放假日期).
    ///
    /// 2026: 国办发明电〔2025〕7号
    /// 2027: 国办发明电〔2026〕10号
    public static let holidays: Set<CivilDay> = {
        var set = Set<CivilDay>()

        // ===== 2026 =====
        set.formUnion(days(2026, 1, 1...3))     // 元旦
        set.formUnion(days(2026, 2, 15...23))   // 春节
        set.formUnion(days(2026, 4, 4...6))     // 清明节
        set.formUnion(days(2026, 5, 1...5))     // 劳动节
        set.formUnion(days(2026, 6, 19...21))   // 端午节
        set.formUnion(days(2026, 9, 25...27))   // 中秋节
        set.formUnion(days(2026, 10, 1...7))    // 国庆节

        // ===== 2027 =====
        set.formUnion(days(2027, 1, 1...3))     // 元旦
        set.formUnion(days(2027, 2, 5...13))    // 春节
        set.formUnion(days(2027, 4, 3...5))     // 清明节
        set.formUnion(days(2027, 5, 1...5))     // 劳动节
        set.insert(CivilDay(2027, 6, 9))        // 端午节
        set.insert(CivilDay(2027, 9, 15))       // 中秋节
        set.formUnion(days(2027, 10, 1...7))    // 国庆节

        return set
    }()

    /// Make-up workdays (调休上班日): weekend days that are working days.
    ///
    /// 2026: 国办发明电〔2025〕7号
    /// 2027: 国办发明电〔2026〕10号
    public static let makeUpWorkdays: Set<CivilDay> = {
        var set = Set<CivilDay>()

        // ===== 2026 =====
        set.insert(CivilDay(2026, 1, 4))        // 元旦调休（周日）
        set.insert(CivilDay(2026, 2, 14))       // 春节调休（周六）
        set.insert(CivilDay(2026, 2, 28))       // 春节调休（周六）
        set.insert(CivilDay(2026, 5, 9))        // 劳动节调休（周六）
        set.insert(CivilDay(2026, 9, 20))       // 国庆节调休（周日）
        set.insert(CivilDay(2026, 10, 10))      // 国庆节调休（周六）

        // ===== 2027 =====
        set.insert(CivilDay(2027, 1, 31))       // 春节调休（周日）
        set.insert(CivilDay(2027, 2, 14))       // 春节调休（周日）
        set.insert(CivilDay(2027, 5, 8))        // 劳动节调休（周六）
        set.insert(CivilDay(2027, 9, 26))       // 国庆节调休（周日）
        set.insert(CivilDay(2027, 10, 9))       // 国庆节调休（周六）

        return set
    }()

    /// Years covered by the built-in data, for display in the UI.
    public static let coveredYears = [2026, 2027]

    private static func days(_ year: Int, _ month: Int, _ range: ClosedRange<Int>) -> [CivilDay] {
        range.map { CivilDay(year, month, $0) }
    }
}
