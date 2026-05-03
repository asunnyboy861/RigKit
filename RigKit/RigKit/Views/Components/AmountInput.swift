import SwiftUI

struct AmountInput: View {
    @Binding var amount: Double
    var label: String = "Amount"

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0.00", value: $amount, format: .currency(code: "USD"))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.system(.body, design: .rounded))
        }
    }
}
