import SwiftUI

@main
struct NailRevenueApp: App {
    @StateObject private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authManager)
                .task { await authManager.bootstrap() }
        }
    }
}
