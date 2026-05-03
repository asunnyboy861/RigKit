import SwiftUI
import SwiftData

struct InvoiceListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = InvoiceViewModel()
    @Query(sort: \Invoice.createdAt, order: .reverse) private var invoices: [Invoice]

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredInvoices) { invoice in
                    NavigationLink {
                        InvoiceDetailView(invoice: invoice)
                    } label: {
                        InvoiceRowView(invoice: invoice)
                    }
                }
            }
            .navigationTitle("Invoices")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(Invoice.InvoiceStatus.allCases, id: \.self) { status in
                            Button {
                                viewModel.selectedFilter = status
                            } label: {
                                Label(status.rawValue, systemImage: status == viewModel.selectedFilter ? "checkmark" : "")
                            }
                        }
                        Divider()
                        Button("All") {
                            viewModel.selectedFilter = nil
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
        }
    }

    private var filteredInvoices: [Invoice] {
        if let filter = viewModel.selectedFilter {
            return invoices.filter { $0.status == filter }
        }
        return invoices
    }
}

struct InvoiceRowView: View {
    let invoice: Invoice

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(invoice.number)
                    .fontWeight(.medium)
                if let client = invoice.job?.client {
                    Text(client.name)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text(invoice.createdAt, format: .dateTime.month().day().year())
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(invoice.total, format: .currency(code: "USD"))
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.semibold)
                StatusBadge(status: invoice.status.rawValue)
            }
        }
        .padding(.vertical, 4)
    }
}
