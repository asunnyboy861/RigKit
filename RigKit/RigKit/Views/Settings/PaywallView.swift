import SwiftUI
import StoreKit

struct PaywallView: View {
    @State private var subscriptionManager = SubscriptionManager()
    @State private var selectedProduct: Product?
    @State private var isPurchasing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                featureComparison
                subscriptionOptions
                restoreButton
                legalLinks
            }
            .padding()
        }
        .background(.regularMaterial)
        .navigationTitle("Upgrade")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await subscriptionManager.loadProducts()
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)
            Text("Unlock RigKit Pro")
                .font(.title2)
                .fontWeight(.bold)
            Text("Unlimited quotes, invoices, and clients")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var featureComparison: some View {
        VStack(alignment: .leading, spacing: 8) {
            FeatureRow(title: "Quotes", free: "5/month", pro: "Unlimited")
            FeatureRow(title: "Invoices", free: "3/month", pro: "Unlimited")
            FeatureRow(title: "Clients", free: "3", pro: "Unlimited")
            FeatureRow(title: "iCloud Sync", free: "No", pro: "Yes")
            FeatureRow(title: "PDF Export", free: "Basic", pro: "Professional")
            FeatureRow(title: "Signature", free: "No", pro: "Yes")
        }
        .padding()
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var subscriptionOptions: some View {
        VStack(spacing: 12) {
            ForEach(subscriptionManager.products, id: \.id) { product in
                Button {
                    selectedProduct = product
                    Task { await purchase(product) }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(product.displayName)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            Text(product.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(product.displayPrice)
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundStyle(.blue)
                    }
                    .padding()
                    .background(selectedProduct?.id == product.id ? Color.blue.opacity(0.1) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedProduct?.id == product.id ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .disabled(isPurchasing)
            }
        }
    }

    private var restoreButton: some View {
        Button("Restore Purchases") {
            Task { await subscriptionManager.restorePurchases() }
        }
        .font(.subheadline)
        .foregroundStyle(.blue)
    }

    private var legalLinks: some View {
        VStack(spacing: 4) {
            Text("Payment will be charged to your Apple ID account at confirmation of purchase.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
            HStack(spacing: 4) {
                Link("Privacy Policy", destination: URL(string: "https://zzoutuo.github.io/RigKit/privacy")!)
                Text("•")
                Link("Terms of Use", destination: URL(string: "https://zzoutuo.github.io/RigKit/terms")!)
            }
            .font(.caption2)
        }
    }

    private func purchase(_ product: Product) async {
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            _ = try await subscriptionManager.purchase(product)
        } catch {
            print("Purchase error: \(error)")
        }
    }
}

struct FeatureRow: View {
    let title: String
    let free: String
    let pro: String

    var body: some View {
        HStack {
            Text(title)
                .frame(width: 80, alignment: .leading)
            Spacer()
            Text(free)
                .frame(width: 60)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(pro)
                .frame(width: 80)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.blue)
        }
    }
}
