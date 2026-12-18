import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case unauthorized
    case server(String)
    case decoding
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL server không hợp lệ."
        case .unauthorized:
            return "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại."
        case .server(let message):
            return message
        case .decoding:
            return "Không thể đọc dữ liệu từ server."
        case .unknown:
            return "Đã có lỗi không xác định xảy ra."
        }
    }
}

struct ErrorDetail: Codable {
    let detail: String
}
