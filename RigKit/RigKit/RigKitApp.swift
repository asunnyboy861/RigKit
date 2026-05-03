import SwiftUI
import SwiftData

@main
struct RigKitApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [
            Client.self,
            Job.self,
            Estimate.self,
            Invoice.self,
            LineItem.self,
            ServiceCatalogItem.self,
            JobPhoto.self,
            BusinessInfo.self
        ])
    }
}
