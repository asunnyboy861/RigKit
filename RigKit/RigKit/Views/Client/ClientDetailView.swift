import SwiftUI
import SwiftData

struct ClientDetailView: View {
    @Bindable var client: Client
    @Environment(\.modelContext) private var modelContext
    @State private var isEditing = false

    var body: some View {
        List {
            Section("Contact") {
                LabeledContent("Name", value: client.name)
                if !client.company.isEmpty {
                    LabeledContent("Company", value: client.company)
                }
                if !client.email.isEmpty {
                    LabeledContent("Email", value: client.email)
                }
                if !client.phone.isEmpty {
                    LabeledContent("Phone", value: client.phone)
                }
            }
            Section("Address") {
                if !client.address.isEmpty {
                    LabeledContent("Address", value: "\(client.address), \(client.city), \(client.state) \(client.zip)")
                }
            }
            if !client.notes.isEmpty {
                Section("Notes") {
                    Text(client.notes)
                }
            }
            Section("Jobs (\(client.jobs.count))") {
                ForEach(client.jobs) { job in
                    NavigationLink {
                        JobDetailView(job: job)
                    } label: {
                        HStack {
                            Text(job.title)
                            Spacer()
                            StatusBadge(status: job.status.rawValue)
                        }
                    }
                }
            }
        }
        .navigationTitle(client.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
