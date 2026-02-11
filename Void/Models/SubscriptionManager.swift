import Combine
import StoreKit
import SwiftUI

@MainActor
final class SubscriptionManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var purchaseState: PurchaseState = .idle
    @Published var isSubscribed = false
    @Published var hasCheckedEntitlement = false

    @Published var testOverride: Bool? = nil

    var isActive: Bool {
        if let override = testOverride { return override }
        return isSubscribed
    }

    static let monthlyID = "PREMIUM"
    static let yearlyID = "VOIDANNUAL"
    static let lifetimeID = "PREMIUM_LIFETIME"

    static let allProductIDs: Set<String> = [monthlyID, yearlyID, lifetimeID]

    private var transactionListener: Task<Void, Never>?

    enum PurchaseState: Equatable {
        case idle, purchasing, purchased, failed(String)
    }

    // Sorted products for display: monthly, yearly, lifetime
    var monthly: Product? { products.first { $0.id == Self.monthlyID } }
    var yearly: Product? { products.first { $0.id == Self.yearlyID } }
    var lifetime: Product? { products.first { $0.id == Self.lifetimeID } }

    init() {
        transactionListener = listenForTransactions()
        Task { await loadProducts() }
        Task { await checkEntitlement() }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Products

    func loadProducts() async {
        do {
            let loaded = try await Product.products(for: Self.allProductIDs)
            products = loaded.sorted { a, b in
                let order: [String: Int] = [Self.monthlyID: 0, Self.yearlyID: 1, Self.lifetimeID: 2]
                return (order[a.id] ?? 9) < (order[b.id] ?? 9)
            }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async {
        purchaseState = .purchasing
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if let transaction = try? verification.payloadValue {
                    await transaction.finish()
                    isSubscribed = true
                    purchaseState = .purchased
                }
            case .userCancelled:
                purchaseState = .idle
            case .pending:
                purchaseState = .idle
            @unknown default:
                purchaseState = .idle
            }
        } catch {
            purchaseState = .failed(error.localizedDescription)
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await checkEntitlement()
    }

    // MARK: - Entitlement

    func checkEntitlement() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if let transaction = try? result.payloadValue,
               Self.allProductIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                found = true
                break
            }
        }
        isSubscribed = found
        hasCheckedEntitlement = true
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if let transaction = try? result.payloadValue {
                    await transaction.finish()
                    await self?.checkEntitlement()
                }
            }
        }
    }

    // MARK: - Test Mode

    var onTestSubscribe: (() -> Void)?
    var onTestUnsubscribe: (() -> Void)?

    func toggleTestMode() {
        if testOverride == nil {
            testOverride = true
            onTestSubscribe?()
        } else if testOverride == true {
            testOverride = false
            onTestUnsubscribe?()
        } else {
            testOverride = nil
        }
        objectWillChange.send()
    }
}
