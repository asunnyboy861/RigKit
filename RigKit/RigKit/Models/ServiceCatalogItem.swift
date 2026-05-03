import Foundation
import SwiftData

@Model
final class ServiceCatalogItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String
    var defaultPrice: Double
    var unit: String
    var itemTypeRaw: String

    var itemType: LineItem.LineItemType {
        get { LineItem.LineItemType(rawValue: itemTypeRaw) ?? .labor }
        set { itemTypeRaw = newValue.rawValue }
    }

    init(name: String, category: String = "", defaultPrice: Double = 0, unit: String = "hr", itemType: LineItem.LineItemType = .labor) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.defaultPrice = defaultPrice
        self.unit = unit
        self.itemTypeRaw = itemType.rawValue
    }
}
