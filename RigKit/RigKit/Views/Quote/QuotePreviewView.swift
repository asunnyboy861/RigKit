import SwiftUI
import SwiftData

struct QuotePreviewView: View {
    let estimate: Estimate
    @State private var showingShareSheet = false
    @State private var pdfURL: URL?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    clientSection
                    itemsSection
                    totalsSection
                    if !estimate.clientMessage.isEmpty {
                        messageSection
                    }
                }
                .padding()
            }
            .navigationTitle("Quote Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        generateAndSharePDF()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = pdfURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("ESTIMATE")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.blue)
            Text(estimate.number)
                .font(.title2)
                .fontWeight(.bold)
            Text(estimate.createdAt, format: .dateTime.month().day().year())
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var clientSection: some View {
        Group {
            if let client = estimate.job?.client {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Bill To").font(.caption).foregroundStyle(.secondary)
                    Text(client.name).fontWeight(.medium)
                    if !client.address.isEmpty {
                        Text(client.address).font(.caption)
                    }
                }
            }
        }
    }

    private var itemsSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Item").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Text("Amount").font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            ForEach(estimate.job?.lineItems ?? []) { item in
                HStack {
                    VStack(alignment: .leading) {
                        Text(item.desc)
                        Text("\(item.quantity) x \(item.unitPrice, format: .currency(code: "USD"))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(item.total, format: .currency(code: "USD"))
                        .font(.system(.body, design: .rounded))
                }
            }
        }
    }

    private var totalsSection: some View {
        VStack(spacing: 4) {
            HStack {
                Text("Subtotal")
                Spacer()
                Text(estimate.subtotal, format: .currency(code: "USD"))
            }
            if estimate.taxRate > 0 {
                HStack {
                    Text("Tax (\(estimate.taxRate, specifier: "%.1f")%)")
                    Spacer()
                    Text(estimate.taxAmount, format: .currency(code: "USD"))
                }
            }
            Divider()
            HStack {
                Text("Total").fontWeight(.bold)
                Spacer()
                Text(estimate.total, format: .currency(code: "USD"))
                    .fontWeight(.bold)
                    .font(.system(.title3, design: .rounded))
            }
        }
    }

    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Message").font(.caption).foregroundStyle(.secondary)
            Text(estimate.clientMessage)
        }
    }

    private func generateAndSharePDF() {
        let generator = PDFGenerator()
        pdfURL = generator.generateEstimatePDF(estimate: estimate)
        showingShareSheet = true
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
