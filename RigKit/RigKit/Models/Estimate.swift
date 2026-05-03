import Foundation
import SwiftData

@Model
final class Estimate {
    @Attribute(.unique) var id: UUID
    var number: String
    var statusRaw: String
    var taxRate: Double
    var validUntil: Date
    var clientMessage: String
    var createdAt: Date

    var job: Job?

    var status: EstimateStatus {
        get { EstimateStatus(rawValue: statusRaw) ?? .draft }
        set { statusRaw = newValue.rawValue }
    }

    enum EstimateStatus: String, Codable {
        case draft = "Draft"
        case sent = "Sent"
        case approved = "Approved"
        case declined = "Declined"
        case expired = "Expired"
    }

    var subtotal: Double {
        job?.lineItems.reduce(0) { $0 + $1.total } ?? 0
    }

    var taxAmount: Double {
        subtotal * taxRate / 100
    }

    var total: Double {
        subtotal + taxAmount
    }

    init() {
        self.id = UUID()
        self.number = "EST-\(Estimate.nextNumber())"
        self.statusRaw = EstimateStatus.draft.rawValue
        self.taxRate = 0
        self.validUntil = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
        self.clientMessage = ""
        self.createdAt = Date()
    }

    private static var counter = 1000
    static func nextNumber() -> Int {
        counter += 1
        return counter
    }
}
