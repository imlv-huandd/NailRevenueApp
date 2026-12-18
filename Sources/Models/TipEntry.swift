import Foundation

/// A tip amount received by a specific staff member on a given day.
/// Modeled independently of `RevenueEntry` since tips aren't tied to one service.
struct TipEntry: Identifiable, Codable, Equatable {
    let id: Int
    var entryDate: String // "yyyy-MM-dd"
    var staffName: String
    var amount: Double
    var note: String?
    var createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case entryDate = "entry_date"
        case staffName = "staff_name"
        case amount
        case note
        case createdAt = "created_at"
    }
}

/// Payload used to create or update a tip entry.
struct TipEntryInput: Codable {
    var entryDate: String // "yyyy-MM-dd"
    var staffName: String
    var amount: Double
    var note: String?

    enum CodingKeys: String, CodingKey {
        case entryDate = "entry_date"
        case staffName = "staff_name"
        case amount
        case note
    }
}
