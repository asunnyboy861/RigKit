import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("iCloudSyncEnabled") private var iCloudSyncEnabled = true
    @AppStorage("defaultTaxRate") private var defaultTaxRate = 0.0
    @Query private var businessInfos: [BusinessInfo]

    var body: some View {
        NavigationStack {
            List {
                businessSection
                catalogSection
                subscriptionSection
                syncSection
                defaultsSection
                aboutSection
            }
            .navigationTitle("Settings")
        }
    }

    private var businessSection: some View {
        Section("Business") {
            NavigationLink {
                BusinessInfoView()
            } label: {
                Label(businessInfos.first?.name.isEmpty == false ? businessInfos.first!.name : "Setup Business Info", systemImage: "building.2")
            }
        }
    }

    private var catalogSection: some View {
        Section("Service Catalog") {
            NavigationLink {
                ServiceCatalogView()
            } label: {
                Label("Service Catalog", systemImage: "list.bullet.clipboard")
            }
        }
    }

    private var subscriptionSection: some View {
        Section("Subscription") {
            NavigationLink {
                PaywallView()
            } label: {
                Label("Manage Subscription", systemImage: "crown")
            }
        }
    }

    private var syncSection: some View {
        Section("Sync") {
            Toggle("iCloud Sync", isOn: $iCloudSyncEnabled)
        }
    }

    private var defaultsSection: some View {
        Section("Defaults") {
            HStack {
                Text("Tax Rate")
                Spacer()
                TextField("0", value: $defaultTaxRate, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 60)
                Text("%")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            NavigationLink {
                ContactSupportView()
            } label: {
                Label("Contact & Support", systemImage: "questionmark.circle")
            }
            Link("Privacy Policy", destination: URL(string: "https://zzoutuo.github.io/RigKit/privacy")!)
            Link("Terms of Use", destination: URL(string: "https://zzoutuo.github.io/RigKit/terms")!)
        }
    }
}
