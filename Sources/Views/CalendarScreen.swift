import SwiftUI

struct CalendarScreen: View {
    @StateObject private var viewModel = CalendarViewModel()
    @State private var selectedDate = Date()
    @State private var showDayDetail = false

    private let calendar = Calendar.current
    private let weekdaySymbols = ["CN", "T2", "T3", "T4", "T5", "T6", "T7"]
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader

                    if viewModel.isLoading {
                        ProgressView().padding(.top, 40)
                    } else {
                        weekdayHeader
                        monthGrid
                    }

                    monthTotalCard
                }
                .padding()
            }
            .navigationTitle("Doanh thu")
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
            .sheet(isPresented: $showDayDetail) {
                DayDetailView(date: selectedDate)
                    .onDisappear { Task { await viewModel.load() } }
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

    private var weekdayHeader: some View {
        LazyVGrid(columns: columns) {
            ForEach(weekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var monthGrid: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Array(daysInGrid.enumerated()), id: \.offset) { _, date in
                if let date {
                    DayCell(
                        date: date,
                        dayTotal: viewModel.total(for: date),
                        isToday: calendar.isDateInToday(date)
                    )
                    .onTapGesture {
                        selectedDate = date
                        showDayDetail = true
                    }
                } else {
                    Color.clear.frame(height: 56)
                }
            }
        }
    }

    private var monthTotalCard: some View {
        HStack {
            Text("Tổng doanh thu tháng")
                .font(.subheadline)
            Spacer()
            Text(viewModel.monthTotal.currencyFormatted)
                .font(.headline)
                .foregroundStyle(.pink)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    /// Builds the month grid, padding the start with blanks so the first day
    /// lines up under its correct weekday column.
    private var daysInGrid: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: viewModel.displayedMonth) else {
            return []
        }
        let firstWeekday = calendar.component(.weekday, from: monthInterval.start)
        let leadingBlanks = (firstWeekday - calendar.firstWeekday + 7) % 7

        var days: [Date?] = Array(repeating: nil, count: leadingBlanks)
        var date = monthInterval.start
        while date < monthInterval.end {
            days.append(date)
            guard let next = calendar.date(byAdding: .day, value: 1, to: date) else { break }
            date = next
        }
        return days
    }
}

private struct DayCell: View {
    let date: Date
    let dayTotal: CalendarDayTotal?
    let isToday: Bool

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    var body: some View {
        VStack(spacing: 2) {
            Text(dayNumber)
                .font(.subheadline.weight(isToday ? .bold : .regular))
                .foregroundStyle(isToday ? Color.pink : .primary)

            if let dayTotal, dayTotal.total > 0 {
                Text(compactAmount(dayTotal.total))
                    .font(.system(size: 9))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .background(Color.pink.opacity(0.85))
                    .clipShape(Capsule())
            } else {
                Text(" ")
                    .font(.system(size: 9))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(isToday ? Color.pink.opacity(0.08) : .clear)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func compactAmount(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "%.1fM", value / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "%.0fK", value / 1_000)
        }
        return String(format: "%.0f", value)
    }
}
