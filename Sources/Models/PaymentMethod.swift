import Foundation

enum PaymentMethod: String, CaseIterable, Identifiable, Codable {
    case cash
    case card
    case transfer
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cash: return "Tiền mặt"
        case .card: return "Thẻ"
        case .transfer: return "Chuyển khoản"
        case .other: return "Khác"
        }
    }
}
