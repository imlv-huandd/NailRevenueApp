import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss

    @State private var salonName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    private var passwordsMatch: Bool { password == confirmPassword }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin tiệm") {
                    TextField("Tên tiệm nail", text: $salonName)
                }
                Section("Tài khoản đăng nhập") {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    SecureField("Mật khẩu (tối thiểu 6 ký tự)", text: $password)
                    SecureField("Nhập lại mật khẩu", text: $confirmPassword)
                }

                if !passwordsMatch && !confirmPassword.isEmpty {
                    Text("Mật khẩu nhập lại không khớp.")
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                if let errorMessage = authManager.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .navigationTitle("Đăng ký")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            await authManager.register(email: email, password: password, salonName: salonName)
                            if authManager.isAuthenticated { dismiss() }
                        }
                    } label: {
                        if authManager.isLoading {
                            ProgressView()
                        } else {
                            Text("Tạo tài khoản")
                        }
                    }
                    .disabled(
                        salonName.isEmpty || email.isEmpty || password.count < 6
                            || !passwordsMatch || authManager.isLoading
                    )
                }
            }
        }
    }
}
