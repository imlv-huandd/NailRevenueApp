import SwiftUI

struct AddEntryView: View {
    @StateObject private var viewModel: EntryFormViewModel
    @Environment(\.dismiss) private var dismiss
    let onSaved: () -> Void

    init(date: Date, editing entry: RevenueEntry?, onSaved: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: EntryFormViewModel(date: date, editing: entry))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin") {
                    DatePicker("Ngày", selection: $viewModel.entryDate, displayedComponents: .date)
                    TextField("Dịch vụ (vd: Gel, Chân tay nước...)", text: $viewModel.serviceName)
                    TextField("Thợ thực hiện (không bắt buộc)", text: $viewModel.staffName)
                }

                Section("Thanh toán") {
                    TextField("Số tiền (VNĐ)", text: $viewModel.amountText)
                        .keyboardType(.numberPad)
                    Picker("Hình thức", selection: $viewModel.paymentMethod) {
                        ForEach(PaymentMethod.allCases) { method in
                            Text(method.displayName).tag(method)
                        }
                    }
                }

                Section("Ghi chú") {
                    TextField("Ghi chú (không bắt buộc)", text: $viewModel.note, axis: .vertical)
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .navigationTitle(viewModel.isEditing ? "Sửa doanh thu" : "Thêm doanh thu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            if await viewModel.save() {
                                onSaved()
                                dismiss()
                            }
                        }
                    } label: {
                        if viewModel.isSaving {
                            ProgressView()
                        } else {
                            Text("Lưu")
                        }
                    }
                    .disabled(!viewModel.isValid || viewModel.isSaving)
                }
            }
        }
    }
}
