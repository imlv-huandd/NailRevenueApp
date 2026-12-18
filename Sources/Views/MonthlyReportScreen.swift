import Charts
import SwiftUI

struct MonthlyReportScreen: View {
    @StateObject private var viewModel = MonthlyReportViewModel()
    private let calendar = Calendar.current

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    monthHeader

                    if viewModel.isLoading {
                        ProgressView().padding(.top, 40)
                    } else if let report = viewModel.report {
                        summaryCards(report)
                        dailyChart(report)
                        breakdownSection(title: "Theo dịch vụ", items: report.byService)
                        breakdownSection(title: "Theo thợ", items: report.byStaff)
                        breakdownSection(title: "Theo hình thức thanh toán", items: report.byPaymentMethod)
                    }
                    if let tipReport = viewModel.tipReport {
                        tipSummaryCards(tipReport)
                        breakdownSection(title: "💰 Tiền tip theo nhân viên", items: tipReport.byStaff)
                    }
                }
                .padding()
            }
            .navigationTitle("Báo cáo tháng")
            .task(id: calendar.dateComponents([.year, .month], from: viewModel.displayedMonth)) {
                await viewModel.load()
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

    private var monthHeader: some View {
        HStack {
            Button { viewModel.goToPreviousMonth() } label: {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text(viewModel.monthTitle)
                .font(.title3.bold())
            Spacer()
            Button { viewModel.goToNextMonth() } label: {
                Image(systemName: "chevron.right")
            }
        }
    }

    private func summaryCards(_ report: MonthlyReport) -> some View {
        VStack(spacing: 12) {
            StatRow(label: "Tổng doanh thu", value: report.total.currencyFormatted, highlighted: true)
            StatRow(label: "Số lượt ghi nhận", value: "\(report.entryCount)")
            StatRow(label: "Trung bình/ngày", value: report.averagePerDay.currencyFormatted)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func dailyChart(_ report: MonthlyReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Doanh thu theo ngày")
                .font(.headline)
            if report.dailyTotals.isEmpty {
                Text("Chưa có dữ liệu.")
                    .foregroundStyle(.secondary)
            } else {
                Chart(report.dailyTotals) { day in
                    BarMark(
                        x: .value("Ngày", dayLabel(day.entryDate)),
                        y: .value("Doanh thu", day.total)
                    )
                    .foregroundStyle(.pink)
                }
                .frame(height: 200)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func breakdownSection(title: String, items: [BreakdownItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            if items.isEmpty {
                Text("Chưa có dữ liệu.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(items) { item in
                    HStack {
                        Text(item.label)
                        Spacer()
                        Text("\(item.entryCount) lượt")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(item.total.currencyFormatted)
                            .font(.subheadline.weight(.semibold))
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func dayLabel(_ entryDate: String) -> String {
        guard let date = DateFormatting.dayFormatter.date(from: entryDate) else { return entryDate }
        return "\(Calendar.current.component(.day, from: date))"
    }

    private func tipSummaryCards(_ tipReport: TipMonthlyReport) -> some View {
        VStack(spacing: 12) {
            StatRow(label: "Tổng tiền tip", value: tipReport.total.currencyFormatted, highlighted: true)
            StatRow(label: "Số lượt tip", value: "\(tipReport.entryCount)")
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct StatRow: View {
    let label: String
    let value: String
    var highlighted: Bool = false

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .font(highlighted ? .title3.bold() : .body.weight(.semibold))
                .foregroundStyle(highlighted ? Color.pink : .primary)
        }
    }
}
