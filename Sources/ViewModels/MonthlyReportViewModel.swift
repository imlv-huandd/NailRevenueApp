import Foundation

@MainActor
final class MonthlyReportViewModel: ObservableObject {
    @Published var displayedMonth: Date
    @Published var report: MonthlyReport?
    @Published var tipReport: TipMonthlyReport?
    @Published var isLoading = false
    @Published var errorMessage: String?

    init(displayedMonth: Date = Date()) {
        self.displayedMonth = displayedMonth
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
            async let fetchedReport = APIClient.shared.monthlyReport(year: year, month: month)
            async let fetchedTipReport = APIClient.shared.tipMonthlyReport(year: year, month: month)
            report = try await fetchedReport
            tipReport = try await fetchedTipReport
        } catch {
            errorMessage = error.localizedDescription
        }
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
