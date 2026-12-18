import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            CalendarScreen()
                .tabItem { Label("Lịch", systemImage: "calendar") }

            MonthlyReportScreen()
                .tabItem { Label("Báo cáo", systemImage: "chart.bar.xaxis") }

            SettingsScreen()
                .tabItem { Label("Cài đặt", systemImage: "gearshape") }
        }
    }
}
