import SwiftUI
import SwiftData

struct ServiceCatalogView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ServiceCatalogItem.category) private var items: [ServiceCatalogItem]
    @State private var showingAddItem = false
    @State private var searchText = ""

    var body: some View {
        List {
            ForEach(groupedItems.sorted(by: { $0.key < $1.key }), id: \.key) { category, categoryItems in
                Section(category.isEmpty ? "Uncategorized" : category) {
                    ForEach(categoryItems) { item in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.name)
                                Text(item.itemType.rawValue)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(item.defaultPrice, format: .currency(code: "USD"))
                                .font(.system(.body, design: .rounded))
                            Text("/\(item.unit)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            let item = categoryItems[index]
                            modelContext.delete(item)
                        }
                    }
                }
            }
        }
        .navigationTitle("Service Catalog")
        .searchable(text: $searchText, prompt: "Search services")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddItem = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddCatalogItemSheet()
        }
        .onAppear {
            if items.isEmpty {
                seedDefaultCatalog()
            }
        }
    }

    private var groupedItems: [String: [ServiceCatalogItem]] {
        let filtered = searchText.isEmpty ? items : items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText)
        }
        return Dictionary(grouping: filtered) { $0.category }
    }

    private func seedDefaultCatalog() {
        let defaults: [(String, String, Double, String, LineItem.LineItemType)] = [
            ("Plumbing", "Service Call", 75, "visit", .labor),
            ("Plumbing", "Drain Cleaning", 150, "visit", .labor),
            ("Plumbing", "Pipe Repair", 200, "visit", .labor),
            ("Plumbing", "Water Heater Install", 500, "job", .labor),
            ("Electrical", "Service Call", 75, "visit", .labor),
            ("Electrical", "Outlet Install", 125, "ea", .labor),
            ("Electrical", "Panel Upgrade", 800, "job", .labor),
            ("Electrical", "Light Fixture", 100, "ea", .labor),
            ("HVAC", "Service Call", 89, "visit", .labor),
            ("HVAC", "AC Repair", 250, "visit", .labor),
            ("HVAC", "Furnace Repair", 275, "visit", .labor),
            ("HVAC", "System Install", 2500, "job", .labor),
            ("General", "Hourly Rate", 65, "hr", .labor),
            ("General", "Trip Charge", 50, "visit", .labor),
            ("Materials", "PVC Pipe", 8, "ft", .material),
            ("Materials", "Copper Pipe", 12, "ft", .material),
            ("Materials", "Wire (14/2)", 3, "ft", .material),
            ("Materials", "Conduit", 5, "ft", .material),
        ]
        for (cat, name, price, unit, type) in defaults {
            let item = ServiceCatalogItem(name: name, category: cat, defaultPrice: price, unit: unit, itemType: type)
            modelContext.insert(item)
        }
    }
}

struct AddCatalogItemSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var category = ""
    @State private var defaultPrice = 0.0
    @State private var unit = "hr"
    @State private var itemType: LineItem.LineItemType = .labor

    var body: some View {
        NavigationStack {
            Form {
                TextField("Service Name", text: $name)
                TextField("Category", text: $category)
                HStack {
                    Text("Price")
                    Spacer()
                    TextField("0", value: $defaultPrice, format: .currency(code: "USD"))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Unit")
                    Spacer()
                    Picker("", selection: $unit) {
                        ForEach(["hr", "visit", "ea", "ft", "job", "sq ft"], id: \.self) { u in
                            Text(u).tag(u)
                        }
                    }
                }
                Picker("Type", selection: $itemType) {
                    ForEach(LineItem.LineItemType.allCases, id: \.self) { t in
                        Text(t.rawValue).tag(t)
                    }
                }
            }
            .navigationTitle("Add Service")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let item = ServiceCatalogItem(name: name, category: category, defaultPrice: defaultPrice, unit: unit, itemType: itemType)
                        modelContext.insert(item)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
