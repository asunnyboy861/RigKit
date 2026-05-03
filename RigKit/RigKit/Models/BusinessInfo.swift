import Foundation
import SwiftData

@Model
final class BusinessInfo {
    @Attribute(.unique) var id: UUID
    var name: String
    var ownerName: String
    var address: String
    var city: String
    var state: String
    var zip: String
    var phone: String
    var email: String
    var paymentInstructions: String
    var taxRate: Double
    var hourlyRate: Double
    var logoData: Data?
    var jobTypeRaw: String
    var isOnboarded: Bool

    var jobType: Job.JobType {
        get { Job.JobType(rawValue: jobTypeRaw) ?? .general }
        set { jobTypeRaw = newValue.rawValue }
    }

    init() {
        self.id = UUID()
        self.name = ""
        self.ownerName = ""
        self.address = ""
        self.city = ""
        self.state = ""
        self.zip = ""
        self.phone = ""
        self.email = ""
        self.paymentInstructions = ""
        self.taxRate = 0
        self.hourlyRate = 0
        self.logoData = nil
        self.jobTypeRaw = Job.JobType.general.rawValue
        self.isOnboarded = false
    }
}
