import SwiftUI
import SwiftData

struct JobListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Job.updatedAt, order: .reverse) private var jobs: [Job]
    @State private var showingNewQuote = false
    @State private var selectedStatus: Job.JobStatus?

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredJobs) { job in
                    NavigationLink {
                        JobDetailView(job: job)
                    } label: {
                        JobRowView(job: job)
                    }
                }
            }
            .navigationTitle("Jobs")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewQuote = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewQuote) {
                QuickQuoteView()
            }
            .searchable(text: .constant(""), prompt: "Search jobs")
        }
    }

    private var filteredJobs: [Job] {
        if let status = selectedStatus {
            return jobs.filter { $0.status == status }
        }
        return jobs
    }
}

struct JobDetailView: View {
    @Bindable var job: Job
    @Environment(\.modelContext) private var modelContext
    @State private var showingInvoice = false

    var body: some View {
        List {
            Section("Details") {
                LabeledContent("Title", value: job.title)
                LabeledContent("Type", value: job.jobType.rawValue)
                LabeledContent("Status", value: job.status.rawValue)
                if let date = job.scheduledDate {
                    LabeledContent("Scheduled", value: date.formatted(date: .abbreviated, time: .shortened))
                }
            }
            Section("Client") {
                if let client = job.client {
                    LabeledContent("Name", value: client.name)
                    if !client.phone.isEmpty {
                        LabeledContent("Phone", value: client.phone)
                    }
                } else {
                    Text("No client assigned").foregroundStyle(.secondary)
                }
            }
            Section("Line Items") {
                ForEach(job.lineItems.sorted(by: { $0.sortOrder < $1.sortOrder })) { item in
                    HStack {
                        Text(item.desc)
                        Spacer()
                        Text(item.total, format: .currency(code: "USD"))
                            .font(.system(.body, design: .rounded))
                    }
                }
                HStack {
                    Text("Total").fontWeight(.semibold)
                    Spacer()
                    let total = job.lineItems.reduce(0) { $0 + $1.total }
                    Text(total, format: .currency(code: "USD"))
                        .fontWeight(.semibold)
                }
            }
            if let estimate = job.estimate {
                Section("Estimate") {
                    LabeledContent("Number", value: estimate.number)
                    LabeledContent("Status", value: estimate.status.rawValue)
                    NavigationLink("View Estimate") {
                        QuotePreviewView(estimate: estimate)
                    }
                }
            }
            if let invoice = job.invoice {
                Section("Invoice") {
                    LabeledContent("Number", value: invoice.number)
                    LabeledContent("Status", value: invoice.status.rawValue)
                    NavigationLink("View Invoice") {
                        InvoiceDetailView(invoice: invoice)
                    }
                }
            }
            if job.estimate != nil && job.invoice == nil {
                Section {
                    Button("Convert to Invoice") {
                        let vm = InvoiceViewModel()
                        _ = vm.convertEstimateToInvoice(estimate: job.estimate!, modelContext: modelContext)
                    }
                    .foregroundStyle(.blue)
                }
            }
        }
        .navigationTitle(job.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
