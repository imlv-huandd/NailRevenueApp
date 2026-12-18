import Foundation

@MainActor
final class AuthManager: ObservableObject {
    @Published var currentUser: AuthUser?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isBootstrapping = true

    var isAuthenticated: Bool { currentUser != nil }

    func bootstrap() async {
        defer { isBootstrapping = false }
        guard TokenStore.shared.read() != nil else { return }
        await refreshCurrentUser()
    }

    func refreshCurrentUser() async {
        do {
            currentUser = try await APIClient.shared.fetchCurrentUser()
        } catch {
            currentUser = nil
        }
    }

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await APIClient.shared.login(email: email, password: password)
            await refreshCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func register(email: String, password: String, salonName: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await APIClient.shared.register(email: email, password: password, salonName: salonName)
            try await APIClient.shared.login(email: email, password: password)
            await refreshCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() {
        TokenStore.shared.delete()
        currentUser = nil
    }
}
