import Foundation
import SwiftData

@Model
final class Job {
    @Attribute(.unique) var id: UUID
    var title: String
    var statusRaw: String
    var jobTypeRaw: String
    var scheduledDate: Date?
    var completedDate: Date?
    var notes: String
    var locationAddress: String
    var createdAt: Date
    var updatedAt: Date

    var client: Client?
    @Relationship(deleteRule: .cascade) var lineItems: [LineItem] = []
    @Relationship(deleteRule: .cascade) var photos: [JobPhoto] = []
    var estimate: Estimate?
    var invoice: Invoice?

    var status: JobStatus {
        get { JobStatus(rawValue: statusRaw) ?? .unassigned }
        set { statusRaw = newValue.rawValue }
    }

    var jobType: JobType {
        get { JobType(rawValue: jobTypeRaw) ?? .general }
        set { jobTypeRaw = newValue.rawValue }
    }

    enum JobStatus: String, Codable, CaseIterable {
        case unassigned = "Unassigned"
        case estimateSent = "Estimate Sent"
        case approved = "Approved"
        case inProgress = "In Progress"
        case invoiceSent = "Invoice Sent"
        case completed = "Completed"
    }

    enum JobType: String, Codable, CaseIterable {
        case plumbing = "Plumbing"
        case electrical = "Electrical"
        case hvac = "HVAC"
        case handyman = "Handyman"
        case landscaping = "Landscaping"
        case painting = "Painting"
        case general = "General"
    }

    init(title: String, jobType: JobType = .general) {
        self.id = UUID()
        self.title = title
        self.statusRaw = JobStatus.unassigned.rawValue
        self.jobTypeRaw = jobType.rawValue
        self.scheduledDate = nil
        self.completedDate = nil
        self.notes = ""
        self.locationAddress = ""
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
