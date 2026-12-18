import SwiftUI

struct DayDetailView: View {
    @StateObject private var viewModel: DayDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showAddEntry = false
    @State private var editingEntry: RevenueEntry?
    @State private var showAddTip = false
    @State private var editingTip: TipEntry?

    private static let titleFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "EEEE, dd/MM/yyyy"
        return formatter
    }()

    init(date: Date) {
        _viewModel = StateObject(wrappedValue: DayDetailViewModel(date: date))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Text("Tổng ngày")
                        Spacer()
                        Text(viewModel.total.currencyFormatted)
                            .bold()
                            .foregroundStyle(.pink)
                    }
                }

                Section("Chi tiết") {
                    if viewModel.entries.isEmpty && !viewModel.isLoading {
                        Text("Chưa có doanh thu nào trong ngày này.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(viewModel.entries) { entry in
                        EntryRow(entry: entry)
                            .contentShape(Rectangle())
                            .onTapGesture { editingEntry = entry }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let entry = viewModel.entries[index]
                            Task { await viewModel.delete(entry) }
                        }
                    }
                }

                Section {
                    HStack {
                        Text("Tổng tip ngày")
                        Spacer()
                        Text(viewModel.tipTotal.currencyFormatted)
                            .bold()
                            .foregroundStyle(.pink)
                    }
                } header: {
                    Text("💰 Tiền tip")
                }

                Section("Chi tiết tip") {
                    if viewModel.tips.isEmpty && !viewModel.isLoading {
                        Text("Chưa có tiền tip nào trong ngày này.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(viewModel.tips) { tip in
                        TipRow(tip: tip)
                            .contentShape(Rectangle())
                            .onTapGesture { editingTip = tip }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let tip = viewModel.tips[index]
                            Task { await viewModel.deleteTip(tip) }
                        }
                    }
                    Button {
                        showAddTip = true
                    } label: {
                        Label("Thêm tiền tip", systemImage: "plus")
                    }
                }
            }
            .navigationTitle(Self.titleFormatter.string(from: viewModel.date).capitalized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Đóng") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddEntry = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task { await viewModel.load() }
            .refreshable { await viewModel.load() }
            .sheet(isPresented: $showAddEntry) {
                AddEntryView(date: viewModel.date, editing: nil) {
                    Task { await viewModel.load() }
                }
            }
            .sheet(item: $editingEntry) { entry in
                AddEntryView(date: viewModel.date, editing: entry) {
                    Task { await viewModel.load() }
                }
            }
            .sheet(isPresented: $showAddTip) {
                AddTipView(date: viewModel.date, editing: nil) {
                    Task { await viewModel.load() }
                }
            }
            .sheet(item: $editingTip) { tip in
                AddTipView(date: viewModel.date, editing: tip) {
                    Task { await viewModel.load() }
                }
            }
            .alert("Lỗi", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}

private struct EntryRow: View {
    let entry: RevenueEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(entry.serviceName)
                    .font(.body.weight(.medium))
                Spacer()
                Text(entry.amount.currencyFormatted)
                    .font(.body.weight(.semibold))
            }
            HStack(spacing: 8) {
                if let staffName = entry.staffName, !staffName.isEmpty {
                    Label(staffName, systemImage: "person")
                }
                Label(entry.paymentMethod.displayName, systemImage: "creditcard")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            if let note = entry.note, !note.isEmpty {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

private struct TipRow: View {
    let tip: TipEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Label(tip.staffName, systemImage: "person")
                    .font(.body.weight(.medium))
                Spacer()
                Text(tip.amount.currencyFormatted)
                    .font(.body.weight(.semibold))
            }
            if let note = tip.note, !note.isEmpty {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
