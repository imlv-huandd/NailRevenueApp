import Foundation

@MainActor
final class DayDetailViewModel: ObservableObject {
    @Published var entries: [RevenueEntry] = []
    @Published var tips: [TipEntry] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    let date: Date
    var dayKey: String { DateFormatting.dayKey(for: date) }

    var total: Double {
        entries.reduce(0) { $0 + $1.amount }
    }

    var tipTotal: Double {
        tips.reduce(0) { $0 + $1.amount }
    }

    init(date: Date) {
        self.date = date
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            async let fetchedEntries = APIClient.shared.listEntries(forDate: dayKey)
            async let fetchedTips = APIClient.shared.listTips(forDate: dayKey)
            entries = try await fetchedEntries
            tips = try await fetchedTips
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ entry: RevenueEntry) async {
        do {
            try await APIClient.shared.deleteEntry(id: entry.id)
            entries.removeAll { $0.id == entry.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteTip(_ tip: TipEntry) async {
        do {
            try await APIClient.shared.deleteTip(id: tip.id)
            tips.removeAll { $0.id == tip.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
