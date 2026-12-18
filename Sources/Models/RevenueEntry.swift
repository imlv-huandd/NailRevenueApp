import Foundation

/// A single revenue entry as returned by the API.
struct RevenueEntry: Identifiable, Codable, Equatable {
    let id: Int
    var entryDate: String // "yyyy-MM-dd"
    var serviceName: String
    var staffName: String?
    var amount: Double
    var paymentMethod: PaymentMethod
    var note: String?
    var createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case entryDate = "entry_date"
        case serviceName = "service_name"
        case staffName = "staff_name"
        case amount
        case paymentMethod = "payment_method"
        case note
        case createdAt = "created_at"
    }
}

/// Payload used to create or update a revenue entry.
struct RevenueEntryInput: Codable {
    var entryDate: String // "yyyy-MM-dd"
    var serviceName: String
    var staffName: String?
    var amount: Double
    var paymentMethod: PaymentMethod
    var note: String?

    enum CodingKeys: String, CodingKey {
        case entryDate = "entry_date"
        case serviceName = "service_name"
        case staffName = "staff_name"
        case amount
        case paymentMethod = "payment_method"
        case note
    }
}
