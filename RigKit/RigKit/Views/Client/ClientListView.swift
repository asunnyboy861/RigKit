import SwiftUI
import SwiftData

struct ClientListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ClientViewModel()
    @State private var showingAddClient = false
    @Query(sort: \Client.name) private var clients: [Client]

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredClients) { client in
                    NavigationLink {
                        ClientDetailView(client: client)
                    } label: {
                        ClientRowView(client: client)
                    }
                }
                .onDelete(perform: deleteClients)
            }
            .navigationTitle("Clients")
            .searchable(text: $viewModel.searchText, prompt: "Search clients")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddClient = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddClient) {
                AddClientSheet()
            }
        }
    }

    private var filteredClients: [Client] {
        if viewModel.searchText.isEmpty { return clients }
        return clients.filter {
            $0.name.localizedCaseInsensitiveContains(viewModel.searchText) ||
            $0.company.localizedCaseInsensitiveContains(viewModel.searchText)
        }
    }

    private func deleteClients(at offsets: IndexSet) {
        for index in offsets {
            let client = filteredClients[index]
            modelContext.delete(client)
        }
    }
}

struct ClientRowView: View {
    let client: Client

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.blue.gradient)
                .frame(width: 40, height: 40)
                .overlay {
                    Text(String(client.name.prefix(1)).uppercased())
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(client.name).fontWeight(.medium)
                if !client.company.isEmpty {
                    Text(client.company).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text("\(client.jobs.count) jobs")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct AddClientSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var company = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var address = ""
    @State private var city = ""
    @State private var state = ""
    @State private var zip = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact") {
                    TextField("Name *", text: $name)
                    TextField("Company", text: $company)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                }
                Section("Address") {
                    TextField("Address", text: $address)
                    TextField("City", text: $city)
                    TextField("State", text: $state)
                    TextField("ZIP", text: $zip)
                }
            }
            .navigationTitle("New Client")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let client = Client(name: name, email: email, phone: phone)
                        client.company = company
                        client.address = address
                        client.city = city
                        client.state = state
                        client.zip = zip
                        modelContext.insert(client)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
