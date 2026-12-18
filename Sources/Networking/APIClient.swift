import Foundation

/// Talks to the FastAPI backend. All calendar/report endpoints require a
/// valid JWT, attached automatically from `TokenStore`.
final class APIClient {
    static let shared = APIClient()

    /// Change this at runtime from Settings when testing against a Mac/LAN
    /// server (e.g. http://192.168.1.50:8000) instead of the simulator's
    /// localhost loopback.
    var baseURL: URL

    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    private init() {
        if let saved = UserDefaults.standard.string(forKey: "apiBaseURL"), let url = URL(string: saved) {
            baseURL = url
        } else {
            baseURL = URL(string: "http://127.0.0.1:8000")!
        }
    }

    // MARK: - Auth

    func register(email: String, password: String, salonName: String) async throws {
        struct Body: Codable {
            let email: String
            let password: String
            let salon_name: String
        }
        let body = try encoder.encode(Body(email: email, password: password, salon_name: salonName))
        _ = try await rawRequest(path: "/auth/register", method: "POST", body: body, authorized: false)
    }

    @discardableResult
    func login(email: String, password: String) async throws -> String {
        var request = URLRequest(url: baseURL.appendingPathComponent("/auth/login"))
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let encodedEmail = email.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? email
        let encodedPassword = password.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? password
        request.httpBody = Data("username=\(encodedEmail)&password=\(encodedPassword)".utf8)

        let data = try await send(request)
        let token = try decode(TokenResponse.self, from: data)
        TokenStore.shared.save(token.accessToken)
        return token.accessToken
    }

    func fetchCurrentUser() async throws -> AuthUser {
        let data = try await rawRequest(path: "/auth/me", method: "GET")
        return try decode(AuthUser.self, from: data)
    }

    // MARK: - Entries

    func createEntry(_ input: RevenueEntryInput) async throws -> RevenueEntry {
        let body = try encoder.encode(input)
        let data = try await rawRequest(path: "/entries", method: "POST", body: body)
        return try decode(RevenueEntry.self, from: data)
    }

    func updateEntry(id: Int, input: RevenueEntryInput) async throws -> RevenueEntry {
        let body = try encoder.encode(input)
        let data = try await rawRequest(path: "/entries/\(id)", method: "PUT", body: body)
        return try decode(RevenueEntry.self, from: data)
    }

    func deleteEntry(id: Int) async throws {
        _ = try await rawRequest(path: "/entries/\(id)", method: "DELETE")
    }

    func listEntries(forDate date: String) async throws -> [RevenueEntry] {
        let data = try await rawRequest(
            path: "/entries",
            method: "GET",
            query: [URLQueryItem(name: "entry_date", value: date)]
        )
        return try decode([RevenueEntry].self, from: data)
    }

    // MARK: - Reports

    func calendarTotals(year: Int, month: Int) async throws -> [CalendarDayTotal] {
        let data = try await rawRequest(
            path: "/reports/calendar",
            method: "GET",
            query: [URLQueryItem(name: "year", value: "\(year)"), URLQueryItem(name: "month", value: "\(month)")]
        )
        return try decode([CalendarDayTotal].self, from: data)
    }

    func monthlyReport(year: Int, month: Int) async throws -> MonthlyReport {
        let data = try await rawRequest(
            path: "/reports/monthly",
            method: "GET",
            query: [URLQueryItem(name: "year", value: "\(year)"), URLQueryItem(name: "month", value: "\(month)")]
        )
        return try decode(MonthlyReport.self, from: data)
    }

    // MARK: - Tips

    func createTip(_ input: TipEntryInput) async throws -> TipEntry {
        let body = try encoder.encode(input)
        let data = try await rawRequest(path: "/tips", method: "POST", body: body)
        return try decode(TipEntry.self, from: data)
    }

    func updateTip(id: Int, input: TipEntryInput) async throws -> TipEntry {
        let body = try encoder.encode(input)
        let data = try await rawRequest(path: "/tips/\(id)", method: "PUT", body: body)
        return try decode(TipEntry.self, from: data)
    }

    func deleteTip(id: Int) async throws {
        _ = try await rawRequest(path: "/tips/\(id)", method: "DELETE")
    }

    func listTips(forDate date: String) async throws -> [TipEntry] {
        let data = try await rawRequest(
            path: "/tips",
            method: "GET",
            query: [URLQueryItem(name: "entry_date", value: date)]
        )
        return try decode([TipEntry].self, from: data)
    }

    func tipMonthlyReport(year: Int, month: Int) async throws -> TipMonthlyReport {
        let data = try await rawRequest(
            path: "/reports/tips",
            method: "GET",
            query: [URLQueryItem(name: "year", value: "\(year)"), URLQueryItem(name: "month", value: "\(month)")]
        )
        return try decode(TipMonthlyReport.self, from: data)
    }

    // MARK: - Core

    private func rawRequest(
        path: String,
        method: String,
        body: Data? = nil,
        query: [URLQueryItem] = [],
        authorized: Bool = true
    ) async throws -> Data {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        if !query.isEmpty {
            components.queryItems = query
        }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = method
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }
        if authorized, let token = TokenStore.shared.read() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return try await send(request)
    }

    private func send(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.unknown }

        switch http.statusCode {
        case 200..<300:
            return data
        case 401:
            TokenStore.shared.delete()
            throw APIError.unauthorized
        default:
            let message = (try? decoder.decode(ErrorDetail.self, from: data))?.detail ?? "Lỗi server (\(http.statusCode))"
            throw APIError.server(message)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}
