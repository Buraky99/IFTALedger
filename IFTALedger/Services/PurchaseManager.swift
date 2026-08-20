import Foundation
import StoreKit

@MainActor
@Observable
final class PurchaseManager {
    static let productID = "com.iftledger.app.unlock"

    private(set) var product: Product?
    private(set) var isUnlocked = false
    private(set) var isLoading = false
    private(set) var lastErrorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            await self?.listenForTransactions()
        }
    }

    func loadProduct() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let products = try await Product.products(for: [Self.productID])
            product = products.first
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    func refreshEntitlements() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                unlocked = true
                break
            }
        }
#if DEBUG
        if UserDefaults.standard.bool(forKey: "debugUnlock") {
            unlocked = true
        }
#endif
        isUnlocked = unlocked
    }

    func purchase() async -> Bool {
        guard let product else {
            await loadProduct()
            guard let product else { return false }
            return await purchase(product)
        }
        return await purchase(product)
    }

    private func purchase(_ product: Product) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    isUnlocked = true
                    return true
                }
                lastErrorMessage = "Unverified transaction"
                return false
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            lastErrorMessage = error.localizedDescription
            return false
        }
    }

    func restore() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

#if DEBUG
    func debugUnlock() {
        UserDefaults.standard.set(true, forKey: "debugUnlock")
        isUnlocked = true
    }
#endif

    private func listenForTransactions() async {
        for await update in Transaction.updates {
            if case .verified(let transaction) = update {
                if transaction.productID == Self.productID {
                    isUnlocked = true
                }
                await transaction.finish()
            }
        }
    }
}
