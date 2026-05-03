import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = DashboardViewModel()
    @State private var showingNewQuote = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    revenueCard
                    statsGrid
                    recentActivitySection
                }
                .padding()
            }
            .navigationTitle("RigKit")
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
            .onAppear {
                viewModel.load(modelContext: modelContext)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var revenueCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Total Revenue")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(viewModel.totalRevenue, format: .currency(code: "USD"))
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(title: "Active Jobs", value: "\(viewModel.activeJobs)", color: .blue)
            StatCard(title: "Pending", value: "\(viewModel.pendingInvoices)", color: .orange)
            StatCard(title: "Overdue", value: "\(viewModel.overdueInvoices)", color: .red)
            StatCard(title: "Revenue", value: viewModel.totalRevenue, format: .currency(code: "USD"), color: .green)
        }
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
            if viewModel.recentJobs.isEmpty {
                ContentUnavailableView("No Jobs Yet", systemImage: "wrench", description: Text("Create your first quote to get started"))
            } else {
                ForEach(viewModel.recentJobs) { job in
                    NavigationLink(value: job) {
                        JobRowView(job: job)
                    }
                }
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    init(title: String, value: String, color: Color) {
        self.title = title
        self.value = value
        self.color = color
    }

    init(title: String, value: Double, format: FloatingPointFormatStyle<Double>.Currency, color: Color) {
        self.title = title
        self.value = value.formatted(format)
        self.color = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct JobRowView: View {
    let job: Job

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(job.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(job.jobType.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            StatusBadge(status: job.status.rawValue)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
