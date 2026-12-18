import Foundation

struct CalendarDayTotal: Identifiable, Codable {
    var id: String { entryDate }
    let entryDate: String // "yyyy-MM-dd"
    let total: Double
    let entryCount: Int

    enum CodingKeys: String, CodingKey {
        case entryDate = "entry_date"
        case total
        case entryCount = "entry_count"
    }
}

struct BreakdownItem: Identifiable, Codable {
    var id: String { label }
    let label: String
    let total: Double
    let entryCount: Int

    enum CodingKeys: String, CodingKey {
        case label
        case total
        case entryCount = "entry_count"
    }
}

struct MonthlyReport: Codable {
    let year: Int
    let month: Int
    let total: Double
    let entryCount: Int
    let averagePerDay: Double
    let byPaymentMethod: [BreakdownItem]
    let byService: [BreakdownItem]
    let byStaff: [BreakdownItem]
    let dailyTotals: [CalendarDayTotal]

    enum CodingKeys: String, CodingKey {
        case year
        case month
        case total
        case entryCount = "entry_count"
        case averagePerDay = "average_per_day"
        case byPaymentMethod = "by_payment_method"
        case byService = "by_service"
        case byStaff = "by_staff"
        case dailyTotals = "daily_totals"
    }
}

/// Monthly tip totals broken down by staff member.
struct TipMonthlyReport: Codable {
    let year: Int
    let month: Int
    let total: Double
    let entryCount: Int
    let averagePerDay: Double
    let byStaff: [BreakdownItem]
    let dailyTotals: [CalendarDayTotal]

    enum CodingKeys: String, CodingKey {
        case year
        case month
        case total
        case entryCount = "entry_count"
        case averagePerDay = "average_per_day"
        case byStaff = "by_staff"
        case dailyTotals = "daily_totals"
    }
}
