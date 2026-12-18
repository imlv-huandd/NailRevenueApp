import Foundation

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var displayedMonth: Date
    @Published var dailyTotals: [String: CalendarDayTotal] = [:]
    @Published var isLoading = false
    @Published var errorMessage: String?

    init(displayedMonth: Date = Date()) {
        self.displayedMonth = displayedMonth
    }

    var monthTotal: Double {
        dailyTotals.values.reduce(0) { $0 + $1.total }
    }

    var monthTitle: String {
        DateFormatting.monthTitleFormatter.string(from: displayedMonth).capitalized
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        let components = Calendar.current.dateComponents([.year, .month], from: displayedMonth)
        guard let year = components.year, let month = components.month else { return }

        do {
            let totals = try await APIClient.shared.calendarTotals(year: year, month: month)
            dailyTotals = Dictionary(uniqueKeysWithValues: totals.map { ($0.entryDate, $0) })
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func total(for date: Date) -> CalendarDayTotal? {
        dailyTotals[DateFormatting.dayKey(for: date)]
    }

    func goToPreviousMonth() {
        if let date = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth) {
            displayedMonth = date
        }
    }

    func goToNextMonth() {
        if let date = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth) {
            displayedMonth = date
        }
    }
}
