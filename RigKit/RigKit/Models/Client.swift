import Foundation
import SwiftData

@Model
final class Client {
    @Attribute(.unique) var id: UUID
    var name: String
    var company: String
    var email: String
    var phone: String
    var address: String
    var city: String
    var state: String
    var zip: String
    var notes: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Job.client)
    var jobs: [Job] = []

    init(name: String, email: String = "", phone: String = "") {
        self.id = UUID()
        self.name = name
        self.email = email
        self.phone = phone
        self.company = ""
        self.address = ""
        self.city = ""
        self.state = ""
        self.zip = ""
        self.notes = ""
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
