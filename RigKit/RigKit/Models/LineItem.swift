import Foundation
import SwiftData

@Model
final class LineItem {
    @Attribute(.unique) var id: UUID
    var desc: String
    var quantity: Double
    var unitPrice: Double
    var itemTypeRaw: String
    var sortOrder: Int

    var job: Job?

    var itemType: LineItemType {
        get { LineItemType(rawValue: itemTypeRaw) ?? .labor }
        set { itemTypeRaw = newValue.rawValue }
    }

    var total: Double {
        quantity * unitPrice
    }

    enum LineItemType: String, Codable, CaseIterable {
        case labor = "Labor"
        case material = "Material"
        case other = "Other"
    }

    init(desc: String, quantity: Double = 1, unitPrice: Double = 0, itemType: LineItemType = .labor) {
        self.id = UUID()
        self.desc = desc
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.itemTypeRaw = itemType.rawValue
        self.sortOrder = 0
    }
}
