import SwiftUI

struct AddTipView: View {
    @StateObject private var viewModel: TipFormViewModel
    @Environment(\.dismiss) private var dismiss
    let onSaved: () -> Void

    init(date: Date, editing tip: TipEntry?, onSaved: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: TipFormViewModel(date: date, editing: tip))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin") {
                    DatePicker("Ngày", selection: $viewModel.entryDate, displayedComponents: .date)
                    TextField("Nhân viên (vd: Lan)", text: $viewModel.staffName)
                    TextField("Số tiền tip (VNĐ)", text: $viewModel.amountText)
                        .keyboardType(.numberPad)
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
            .navigationTitle(viewModel.isEditing ? "Sửa tiền tip" : "Thêm tiền tip")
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
