import SwiftUI

struct LineItemEditor: View {
    @Binding var item: LineItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Description", text: $item.desc)
                    Picker("Type", selection: Binding(
                        get: { item.itemType },
                        set: { item.itemType = $0 }
                    )) {
                        ForEach(LineItem.LineItemType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                }
                Section("Pricing") {
                    HStack {
                        Text("Qty")
                        Spacer()
                        TextField("1", value: $item.quantity, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    HStack {
                        Text("Price")
                        Spacer()
                        TextField("0.00", value: $item.unitPrice, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                Section("Total") {
                    Text(item.total, format: .currency(code: "USD"))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
