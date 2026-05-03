import Foundation
import SwiftData
import Observation

@Observable
final class InvoiceViewModel {
    var selectedFilter: Invoice.InvoiceStatus?

    func invoices(for modelContext: ModelContext) -> [Invoice] {
        let descriptor = FetchDescriptor<Invoice>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        do {
            let all = try modelContext.fetch(descriptor)
            if let filter = selectedFilter {
                return all.filter { $0.status == filter }
            }
            return all
        } catch {
            return []
        }
    }

    func convertEstimateToInvoice(estimate: Estimate, modelContext: ModelContext) -> Invoice {
        let invoice = Invoice()
        invoice.job = estimate.job
        invoice.taxRate = estimate.taxRate
        estimate.job?.invoice = invoice
        estimate.job?.status = .invoiceSent
        modelContext.insert(invoice)
        do {
            try modelContext.save()
        } catch {
            print("Save error: \(error)")
        }
        return invoice
    }

    func markAsPaid(invoice: Invoice, modelContext: ModelContext) {
        invoice.status = .paid
        invoice.paidAt = Date()
        invoice.job?.status = .completed
        do {
            try modelContext.save()
        } catch {
            print("Save error: \(error)")
        }
    }

    func markAsOverdue(invoice: Invoice) {
        if invoice.status == .sent && invoice.dueDate < Date() {
            invoice.status = .overdue
        }
    }
}
