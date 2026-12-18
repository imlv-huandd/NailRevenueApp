import Foundation

@MainActor
final class EntryFormViewModel: ObservableObject {
    @Published var entryDate: Date
    @Published var serviceName: String
    @Published var staffName: String
    @Published var amountText: String
    @Published var paymentMethod: PaymentMethod
    @Published var note: String
    @Published var isSaving = false
    @Published var errorMessage: String?

    private let editingEntryId: Int?

    var isEditing: Bool { editingEntryId != nil }

    var isValid: Bool {
        !serviceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (Double(amountText) ?? 0) > 0
    }

    init(date: Date, editing entry: RevenueEntry? = nil) {
        editingEntryId = entry?.id
        serviceName = entry?.serviceName ?? ""
        staffName = entry?.staffName ?? ""
        amountText = entry.map { String(format: "%.0f", $0.amount) } ?? ""
        paymentMethod = entry?.paymentMethod ?? .cash
        note = entry?.note ?? ""
        if let entry, let parsedDate = DateFormatting.dayFormatter.date(from: entry.entryDate) {
            entryDate = parsedDate
        } else {
            entryDate = date
        }
    }

    func save() async -> Bool {
        guard let amount = Double(amountText), amount > 0 else {
            errorMessage = "Vui lòng nhập số tiền hợp lệ."
            return false
        }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let input = RevenueEntryInput(
            entryDate: DateFormatting.dayKey(for: entryDate),
            serviceName: serviceName.trimmingCharacters(in: .whitespacesAndNewlines),
            staffName: staffName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : staffName,
            amount: amount,
            paymentMethod: paymentMethod,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note
        )

        do {
            if let editingEntryId {
                _ = try await APIClient.shared.updateEntry(id: editingEntryId, input: input)
            } else {
                _ = try await APIClient.shared.createEntry(input)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
