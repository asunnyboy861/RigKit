import Foundation
import StoreKit
import Observation

@Observable
final class SubscriptionManager {
    var isPro = false
    var isProPlusPayment = false
    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []

    static let productIDs = [
        "com.zzoutuo.RigKit.proMonthly",
        "com.zzoutuo.RigKit.proYearly",
        "com.zzoutuo.RigKit.propayMonthly",
        "com.zzoutuo.RigKit.propayYearly"
    ]

    var isSubscribed: Bool {
        !purchasedProductIDs.isEmpty
    }

    var canCreateQuote: Bool {
        isSubscribed || quoteCount < 5
    }

    var canCreateInvoice: Bool {
        isSubscribed || invoiceCount < 3
    }

    var canAddClient: Bool {
        isSubscribed || clientCount < 3
    }

    private var quoteCount = 0
    private var invoiceCount = 0
    private var clientCount = 0

    private var transactionListener: Task<Void, Never>?

    init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: SubscriptionManager.productIDs)
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            purchasedProductIDs.insert(transaction.productID)
            updateSubscriptionStatus()
            await transaction.finish()
            return transaction
        case .userCancelled:
            return nil
        case .pending:
            return nil
        @unknown default:
            return nil
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
        } catch {
            print("Restore error: \(error)")
        }
        await updatePurchasedProducts()
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                do {
                    let transaction = try self?.checkVerified(result)
                    await transaction?.finish()
                    await self?.updatePurchasedProducts()
                } catch {
                    print("Transaction error: \(error)")
                }
            }
        }
    }

    private func updatePurchasedProducts() async {
        var purchased: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                purchased.insert(transaction.productID)
                await transaction.finish()
            }
        }
        purchasedProductIDs = purchased
        updateSubscriptionStatus()
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    private func updateSubscriptionStatus() {
        isPro = purchasedProductIDs.contains("com.zzoutuo.RigKit.proMonthly") ||
                purchasedProductIDs.contains("com.zzoutuo.RigKit.proYearly")
        isProPlusPayment = purchasedProductIDs.contains("com.zzoutuo.RigKit.propayMonthly") ||
                           purchasedProductIDs.contains("com.zzoutuo.RigKit.propayYearly")
    }

    enum StoreError: Error {
        case failedVerification
    }
}
