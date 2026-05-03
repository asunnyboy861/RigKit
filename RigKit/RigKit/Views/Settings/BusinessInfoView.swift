import SwiftUI
import SwiftData

struct BusinessInfoView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var businessInfos: [BusinessInfo]
    @State private var name = ""
    @State private var ownerName = ""
    @State private var address = ""
    @State private var city = ""
    @State private var state = ""
    @State private var zip = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var paymentInstructions = ""
    @State private var taxRate = 0.0
    @State private var hourlyRate = 0.0
    @State private var jobType: Job.JobType = .general

    var body: some View {
        Form {
            Section("Business Name") {
                TextField("Business Name", text: $name)
                TextField("Owner Name", text: $ownerName)
            }
            Section("Contact") {
                TextField("Phone", text: $phone)
                    .keyboardType(.phonePad)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
            }
            Section("Address") {
                TextField("Address", text: $address)
                TextField("City", text: $city)
                TextField("State", text: $state)
                TextField("ZIP", text: $zip)
            }
            Section("Defaults") {
                Picker("Trade Type", selection: $jobType) {
                    ForEach(Job.JobType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                HStack {
                    Text("Default Tax Rate")
                    Spacer()
                    TextField("0", value: $taxRate, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                    Text("%")
                }
                HStack {
                    Text("Hourly Rate")
                    Spacer()
                    TextField("0", value: $hourlyRate, format: .currency(code: "USD"))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }
            Section("Payment Instructions") {
                TextField("Payment instructions for clients", text: $paymentInstructions, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
        .navigationTitle("Business Info")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let info = businessInfos.first {
                name = info.name
                ownerName = info.ownerName
                address = info.address
                city = info.city
                state = info.state
                zip = info.zip
                phone = info.phone
                email = info.email
                paymentInstructions = info.paymentInstructions
                taxRate = info.taxRate
                hourlyRate = info.hourlyRate
                jobType = info.jobType
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") {
                    saveBusinessInfo()
                }
            }
        }
    }

    private func saveBusinessInfo() {
        let info: BusinessInfo
        if let existing = businessInfos.first {
            info = existing
        } else {
            info = BusinessInfo()
            modelContext.insert(info)
        }
        info.name = name
        info.ownerName = ownerName
        info.address = address
        info.city = city
        info.state = state
        info.zip = zip
        info.phone = phone
        info.email = email
        info.paymentInstructions = paymentInstructions
        info.taxRate = taxRate
        info.hourlyRate = hourlyRate
        info.jobType = jobType
        info.isOnboarded = true
    }
}
