import Foundation

@MainActor
final class TipFormViewModel: ObservableObject {
    @Published var entryDate: Date
    @Published var staffName: String
    @Published var amountText: String
    @Published var note: String
    @Published var isSaving = false
    @Published var errorMessage: String?

    private let editingTipId: Int?

    var isEditing: Bool { editingTipId != nil }

    var isValid: Bool {
        !staffName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (Double(amountText) ?? 0) > 0
    }

    init(date: Date, editing tip: TipEntry? = nil) {
        editingTipId = tip?.id
        staffName = tip?.staffName ?? ""
        amountText = tip.map { String(format: "%.0f", $0.amount) } ?? ""
        note = tip?.note ?? ""
        if let tip, let parsedDate = DateFormatting.dayFormatter.date(from: tip.entryDate) {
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
        guard !staffName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Vui lòng nhập tên nhân viên."
            return false
        }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let input = TipEntryInput(
            entryDate: DateFormatting.dayKey(for: entryDate),
            staffName: staffName.trimmingCharacters(in: .whitespacesAndNewlines),
            amount: amount,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note
        )

        do {
            if let editingTipId {
                _ = try await APIClient.shared.updateTip(id: editingTipId, input: input)
            } else {
                _ = try await APIClient.shared.createTip(input)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
