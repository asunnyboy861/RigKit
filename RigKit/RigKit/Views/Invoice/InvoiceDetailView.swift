import SwiftUI
import SwiftData

struct InvoiceDetailView: View {
    @Bindable var invoice: Invoice
    @Environment(\.modelContext) private var modelContext
    @State private var showingShareSheet = false
    @State private var pdfURL: URL?

    var body: some View {
        List {
            Section("Invoice Details") {
                LabeledContent("Number", value: invoice.number)
                LabeledContent("Status", value: invoice.status.rawValue)
                LabeledContent("Created", value: invoice.createdAt.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Due", value: invoice.dueDate.formatted(date: .abbreviated, time: .omitted))
            }
            Section("Client") {
                if let client = invoice.job?.client {
                    LabeledContent("Name", value: client.name)
                    if !client.email.isEmpty {
                        LabeledContent("Email", value: client.email)
                    }
                }
            }
            Section("Items") {
                ForEach(invoice.job?.lineItems ?? []) { item in
                    HStack {
                        Text(item.desc)
                        Spacer()
                        Text(item.total, format: .currency(code: "USD"))
                            .font(.system(.body, design: .rounded))
                    }
                }
            }
            Section("Totals") {
                HStack {
                    Text("Subtotal")
                    Spacer()
                    Text(invoice.subtotal, format: .currency(code: "USD"))
                }
                if invoice.taxRate > 0 {
                    HStack {
                        Text("Tax (\(invoice.taxRate, specifier: "%.1f")%)")
                        Spacer()
                        Text(invoice.taxAmount, format: .currency(code: "USD"))
                    }
                }
                HStack {
                    Text("Total").fontWeight(.bold)
                    Spacer()
                    Text(invoice.total, format: .currency(code: "USD"))
                        .fontWeight(.bold)
                        .font(.system(.title3, design: .rounded))
                }
            }
            Section {
                if invoice.status != .paid {
                    Button("Mark as Paid") {
                        let vm = InvoiceViewModel()
                        vm.markAsPaid(invoice: invoice, modelContext: modelContext)
                    }
                    .foregroundStyle(.green)
                }
                Button("Share PDF") {
                    let generator = PDFGenerator()
                    pdfURL = generator.generateInvoicePDF(invoice: invoice)
                    showingShareSheet = true
                }
            }
        }
        .navigationTitle("Invoice")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingShareSheet) {
            if let url = pdfURL {
                ShareSheet(items: [url])
            }
        }
    }
}
