import Foundation
import SwiftData
import Observation

@Observable
final class ClientViewModel {
    var searchText = ""

    func clients(for modelContext: ModelContext) -> [Client] {
        let descriptor = FetchDescriptor<Client>(sortBy: [SortDescriptor(\.name)])
        do {
            let all = try modelContext.fetch(descriptor)
            if searchText.isEmpty {
                return all
            }
            return all.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.company.localizedCaseInsensitiveContains(searchText) ||
                $0.email.localizedCaseInsensitiveContains(searchText)
            }
        } catch {
            return []
        }
    }

    func addClient(name: String, email: String, phone: String, modelContext: ModelContext) -> Client {
        let client = Client(name: name, email: email, phone: phone)
        modelContext.insert(client)
        do {
            try modelContext.save()
        } catch {
            print("Save error: \(error)")
        }
        return client
    }

    func deleteClient(_ client: Client, modelContext: ModelContext) {
        modelContext.delete(client)
        do {
            try modelContext.save()
        } catch {
            print("Save error: \(error)")
        }
    }
}
