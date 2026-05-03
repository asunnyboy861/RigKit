import Foundation
import SwiftData
import Observation

@Observable
final class DashboardViewModel {
    var totalRevenue: Double = 0
    var pendingInvoices: Int = 0
    var overdueInvoices: Int = 0
    var activeJobs: Int = 0
    var recentJobs: [Job] = []

    func load(modelContext: ModelContext) {
        do {
            let invoices = try modelContext.fetch(FetchDescriptor<Invoice>())
            totalRevenue = invoices.filter { $0.status == .paid }.reduce(0) { $0 + $1.total }
            pendingInvoices = invoices.filter { $0.status == .sent }.count
            overdueInvoices = invoices.filter { $0.status == .overdue }.count

            let jobs = try modelContext.fetch(FetchDescriptor<Job>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]))
            activeJobs = jobs.filter { $0.status == .inProgress }.count
            recentJobs = Array(jobs.prefix(5))
        } catch {
            print("Load error: \(error)")
        }
    }
}
