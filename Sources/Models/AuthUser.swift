import Foundation

struct AuthUser: Codable {
    let id: Int
    let email: String
    let salonName: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case salonName = "salon_name"
        case createdAt = "created_at"
    }
}

struct TokenResponse: Codable {
    let accessToken: String
    let tokenType: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}
