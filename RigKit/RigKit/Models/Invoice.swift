import Foundation
import SwiftData

@Model
final class Invoice {
    @Attribute(.unique) var id: UUID
    var number: String
    var statusRaw: String
    var taxRate: Double
    var dueDate: Date
    var paymentTerms: String
    var createdAt: Date
    var paidAt: Date?
    var paymentMethod: String?

    var job: Job?

    var status: InvoiceStatus {
        get { InvoiceStatus(rawValue: statusRaw) ?? .draft }
        set { statusRaw = newValue.rawValue }
    }

    enum InvoiceStatus: String, Codable, CaseIterable {
        case draft = "Draft"
        case sent = "Sent"
        case viewed = "Viewed"
        case paid = "Paid"
        case overdue = "Overdue"
        case cancelled = "Cancelled"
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
        self.number = "INV-\(Invoice.nextNumber())"
        self.statusRaw = InvoiceStatus.draft.rawValue
        self.taxRate = 0
        self.dueDate = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()
        self.paymentTerms = "Net 30"
        self.createdAt = Date()
    }

    private static var counter = 1000
    static func nextNumber() -> Int {
        counter += 1
        return counter
    }
}
