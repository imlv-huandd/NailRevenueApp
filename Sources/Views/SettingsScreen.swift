import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var baseURLText = APIClient.shared.baseURL.absoluteString
    @State private var savedConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Tài khoản") {
                    if let user = authManager.currentUser {
                        LabeledContent("Tiệm", value: user.salonName)
                        LabeledContent("Email", value: user.email)
                    }
                }

                Section("Kết nối server") {
                    TextField("Base URL (vd: http://192.168.1.10:8000)", text: $baseURLText)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Button("Lưu địa chỉ server") {
                        guard let url = URL(string: baseURLText) else { return }
                        APIClient.shared.baseURL = url
                        UserDefaults.standard.set(baseURLText, forKey: "apiBaseURL")
                        savedConfirmation = true
                    }
                    if savedConfirmation {
                        Text("Đã lưu.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button("Đăng xuất", role: .destructive) {
                        authManager.logout()
                    }
                }
            }
            .navigationTitle("Cài đặt")
        }
    }
}
