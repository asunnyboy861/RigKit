import Foundation
import SwiftData
import Observation

@Observable
final class QuoteViewModel {
    var clientName = ""
    var jobTitle = ""
    var jobType: Job.JobType = .general
    var lineItems: [LineItem] = []
    var taxRate: Double = 0
    var clientMessage = ""
    var showingServiceCatalog = false
    var showingPreview = false

    var subtotal: Double {
        lineItems.reduce(0) { $0 + $1.total }
    }

    var taxAmount: Double {
        subtotal * taxRate / 100
    }

    var total: Double {
        subtotal + taxAmount
    }

    func addLineItem(_ item: LineItem) {
        item.sortOrder = lineItems.count
        lineItems.append(item)
    }

    func removeLineItem(at index: Int) {
        guard index < lineItems.count else { return }
        lineItems.remove(at: index)
        for i in lineItems.indices {
            lineItems[i].sortOrder = i
        }
    }

    func addFromCatalog(_ catalogItem: ServiceCatalogItem) {
        let item = LineItem(
            desc: catalogItem.name,
            quantity: 1,
            unitPrice: catalogItem.defaultPrice,
            itemType: catalogItem.itemType
        )
        addLineItem(item)
    }

    func saveQuote(modelContext: ModelContext, client: Client?) {
        let job = Job(title: jobTitle, jobType: jobType)
        job.client = client
        job.status = .estimateSent

        for item in lineItems {
            item.job = job
            modelContext.insert(item)
        }

        let estimate = Estimate()
        estimate.job = job
        estimate.taxRate = taxRate
        estimate.clientMessage = clientMessage
        job.estimate = estimate

        modelContext.insert(job)
        modelContext.insert(estimate)

        do {
            try modelContext.save()
        } catch {
            print("Save error: \(error)")
        }
    }
}
