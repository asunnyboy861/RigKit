import SwiftUI

struct ContactSupportView: View {
    @State private var feedbackText = ""
    @State private var feedbackType = "General"
    @State private var showingSuccess = false

    private let feedbackTypes = ["General", "Bug Report", "Feature Request", "Billing"]

    var body: some View {
        Form {
            Section("Contact Us") {
                Picker("Type", selection: $feedbackType) {
                    ForEach(feedbackTypes, id: \.self) { type in
                        Text(type).tag(type)
                    }
                }
                TextField("Email (optional)", text: .constant(""))
                    .keyboardType(.emailAddress)
            }
            Section("Message") {
                TextField("Describe your issue or feedback", text: $feedbackText, axis: .vertical)
                    .lineLimit(5...10)
            }
            Section {
                Button("Send Feedback") {
                    submitFeedback()
                }
                .disabled(feedbackText.isEmpty)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Contact & Support")
        .alert("Thank You!", isPresented: $showingSuccess) {
            Button("OK") { feedbackText = "" }
        } message: {
            Text("Your feedback has been received. We'll get back to you soon.")
        }
    }

    private func submitFeedback() {
        let payload: [String: String] = [
            "type": feedbackType,
            "message": feedbackText,
            "app": "RigKit",
            "version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
        ]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload),
              let jsonString = String(data: jsonData, encoding: .utf8) else { return }

        let url = URL(string: "https://formspree.io/f/your-form-id")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data(jsonString.utf8)

        URLSession.shared.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    showingSuccess = true
                }
            }
        }.resume()
    }
}
