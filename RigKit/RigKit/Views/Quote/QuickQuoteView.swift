import SwiftUI
import SwiftData

struct QuickQuoteView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = QuoteViewModel()
    @State private var selectedClient: Client?
    @State private var step = 0
    @State private var showingClientPicker = false
    @State private var showingNewClient = false
    @State private var newClientName = ""
    @State private var newClientEmail = ""
    @State private var newClientPhone = ""
    @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case clientName, jobTitle, itemDesc, itemPrice
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                stepIndicator
                TabView(selection: $step) {
                    clientStep.tag(0)
                    itemsStep.tag(1)
                    previewStep.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: step)
            }
            .navigationTitle("New Quote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if step < 2 {
                        Button("Next") { withAnimation { step += 1 } }
                            .disabled(step == 0 && selectedClient == nil)
                    } else {
                        Button("Save") { saveAndDismiss() }
                    }
                }
            }
            .sheet(isPresented: $showingClientPicker) {
                ClientPickerSheet(selectedClient: $selectedClient)
            }
            .sheet(isPresented: $showingNewClient) {
                NewClientInlineSheet(name: $newClientName, email: $newClientEmail, phone: $newClientPhone)
            }
        }
    }

    private var stepIndicator: some View {
        HStack(spacing: 8) {
            StepDot(number: 1, isComplete: step > 0, isActive: step == 0)
            Rectangle().frame(height: 2).foregroundStyle(step > 0 ? Color.blue : Color.gray.opacity(0.3))
            StepDot(number: 2, isComplete: step > 1, isActive: step == 1)
            Rectangle().frame(height: 2).foregroundStyle(step > 1 ? Color.blue : Color.gray.opacity(0.3))
            StepDot(number: 3, isComplete: step > 2, isActive: step == 2)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 12)
    }

    private var clientStep: some View {
        Form {
            Section("Client") {
                if let client = selectedClient {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(client.name).fontWeight(.medium)
                            if !client.email.isEmpty {
                                Text(client.email).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Button("Change") { showingClientPicker = true }
                    }
                } else {
                    Button("Select Client") { showingClientPicker = true }
                    Button("Add New Client") { showingNewClient = true }
                }
            }
            Section("Job Details") {
                TextField("Job Title", text: $viewModel.jobTitle)
                    .focused($focusedField, equals: .jobTitle)
                Picker("Job Type", selection: $viewModel.jobType) {
                    ForEach(Job.JobType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
            }
        }
    }

    private var itemsStep: some View {
        Form {
            Section("Line Items") {
                ForEach(viewModel.lineItems) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.desc)
                            Text(item.itemType.rawValue).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(item.total, format: .currency(code: "USD"))
                            .font(.system(.body, design: .rounded))
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            if let idx = viewModel.lineItems.firstIndex(of: item) {
                                viewModel.removeLineItem(at: idx)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                Button {
                    let item = LineItem(desc: "New Item", quantity: 1, unitPrice: 0)
                    viewModel.addLineItem(item)
                } label: {
                    Label("Add Item", systemImage: "plus")
                }
            }
            Section("Tax") {
                HStack {
                    Text("Tax Rate")
                    Spacer()
                    TextField("0", value: $viewModel.taxRate, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                    Text("%")
                }
            }
            Section("Totals") {
                HStack {
                    Text("Subtotal")
                    Spacer()
                    Text(viewModel.subtotal, format: .currency(code: "USD"))
                }
                if viewModel.taxRate > 0 {
                    HStack {
                        Text("Tax")
                        Spacer()
                        Text(viewModel.taxAmount, format: .currency(code: "USD"))
                    }
                }
                HStack {
                    Text("Total").fontWeight(.semibold)
                    Spacer()
                    Text(viewModel.total, format: .currency(code: "USD"))
                        .fontWeight(.semibold)
                        .font(.system(.body, design: .rounded))
                }
            }
        }
    }

    private var previewStep: some View {
        Form {
            Section("Quote Summary") {
                LabeledContent("Client", value: selectedClient?.name ?? "—")
                LabeledContent("Job", value: viewModel.jobTitle)
                LabeledContent("Type", value: viewModel.jobType.rawValue)
            }
            Section("Items") {
                ForEach(viewModel.lineItems) { item in
                    HStack {
                        Text(item.desc)
                        Spacer()
                        Text(item.total, format: .currency(code: "USD"))
                    }
                }
            }
            Section("Total") {
                HStack {
                    Text("Total").fontWeight(.bold)
                    Spacer()
                    Text(viewModel.total, format: .currency(code: "USD"))
                        .fontWeight(.bold)
                        .font(.system(.title3, design: .rounded))
                }
            }
            Section("Message") {
                TextField("Message to client", text: $viewModel.clientMessage, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
    }

    private func saveAndDismiss() {
        viewModel.saveQuote(modelContext: modelContext, client: selectedClient)
        dismiss()
    }
}

struct StepDot: View {
    let number: Int
    let isComplete: Bool
    let isActive: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isComplete ? Color.blue : (isActive ? Color.blue : Color.gray.opacity(0.3)))
                .frame(width: 28, height: 28)
            if isComplete {
                Image(systemName: "checkmark")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            } else {
                Text("\(number)")
                    .font(.caption.bold())
                    .foregroundStyle(isActive ? .white : .gray)
            }
        }
    }
}

struct ClientPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Client.name) private var clients: [Client]
    @Binding var selectedClient: Client?
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredClients) { client in
                    Button {
                        selectedClient = client
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(client.name).foregroundStyle(.primary)
                                if !client.company.isEmpty {
                                    Text(client.company).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if selectedClient?.id == client.id {
                                Image(systemName: "checkmark").foregroundStyle(.blue)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText)
            .navigationTitle("Select Client")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var filteredClients: [Client] {
        if searchText.isEmpty { return clients }
        return clients.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.company.localizedCaseInsensitiveContains(searchText)
        }
    }
}

struct NewClientInlineSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var name: String
    @Binding var email: String
    @Binding var phone: String

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                TextField("Phone", text: $phone)
                    .keyboardType(.phonePad)
            }
            .navigationTitle("New Client")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") { dismiss() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }
}
