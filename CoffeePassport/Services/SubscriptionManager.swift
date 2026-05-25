import Foundation
import Observation
import StoreKit

@MainActor
@Observable
final class SubscriptionManager {
    static let premiumProductID = "coffee_passport_premium_monthly"

    private(set) var product: Product?
    private(set) var isPremium = false
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var updatesTask: Task<Void, Never>?

    deinit {
        updatesTask?.cancel()
    }

    func prepare() async {
        isLoading = true
        defer { isLoading = false }

        do {
            product = try await Product.products(for: [Self.premiumProductID]).first
        } catch {
            errorMessage = error.localizedDescription
        }
        await refreshEntitlement()
        observeTransactions()
    }

    func purchase() async {
        guard let product else { return }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try verified(verification)
                await transaction.finish()
                await refreshEntitlement()
            case .pending, .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await refreshEntitlement()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshEntitlement() async {
        var cachedEntitlement = false
        for await result in Transaction.currentEntitlements {
            if let transaction = try? verified(result),
               transaction.productID == Self.premiumProductID {
                cachedEntitlement = true
                break
            }
        }

        guard let subscription = product?.subscription else {
            isPremium = cachedEntitlement
            return
        }

        do {
            let statuses = try await subscription.status
            isPremium = statuses.contains { status in
                status.state == .subscribed || status.state == .inGracePeriod
            }
        } catch {
            isPremium = cachedEntitlement
            errorMessage = error.localizedDescription
        }
    }

    private func observeTransactions() {
        guard updatesTask == nil else { return }
        updatesTask = Task {
            for await update in Transaction.updates {
                if let transaction = try? verified(update) {
                    await transaction.finish()
                    await refreshEntitlement()
                }
            }
        }
    }

    private func verified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let signedType):
            return signedType
        case .unverified:
            throw StoreError.failedVerification
        }
    }

    private enum StoreError: Error {
        case failedVerification
    }
}
