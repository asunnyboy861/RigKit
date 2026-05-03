import Foundation
import SwiftData

@Model
final class JobPhoto {
    @Attribute(.unique) var id: UUID
    var imageData: Data
    var typeRaw: String
    var caption: String
    var createdAt: Date

    var job: Job?

    enum PhotoType: String, Codable {
        case before = "Before"
        case after = "After"
        case progress = "Progress"
    }

    var type: PhotoType {
        get { PhotoType(rawValue: typeRaw) ?? .before }
        set { typeRaw = newValue.rawValue }
    }

    init(imageData: Data, type: PhotoType = .before, caption: String = "") {
        self.id = UUID()
        self.imageData = imageData
        self.typeRaw = type.rawValue
        self.caption = caption
        self.createdAt = Date()
    }
}
