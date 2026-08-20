//
//  StoreManager.swift
//  Vrata
//
//  StoreKit 2 subscription manager. Handles product loading,
//  purchasing, transaction verification, and entitlement state.
//

import SwiftUI
import StoreKit
import Observation

// MARK: - Product Identifiers

enum VrataProduct {
    static let monthlyID = "com.biosync.vrata.premium.monthly"
    static let annualID  = "com.biosync.vrata.premium.yearly"

    static let allIDs: [String] = [monthlyID, annualID]
}

// MARK: - Store Manager

@Observable
final class StoreManager {

    // Keep static accessors for backward compatibility
    static let annualProductID = VrataProduct.annualID
    static let monthlyProductID = VrataProduct.monthlyID

    // MARK: Entitlement

    /// Whether the user has an active Pro subscription.
    var isPremium: Bool = false

    /// The currently active product ID, if any.
    var activeProductID: String?

    /// The renewal state text for display.
    var renewalInfo: String = ""

    // MARK: Products

    /// Loaded StoreKit products.
    var products: [Product] = []

    /// The annual product.
    var annualProduct: Product? {
        products.first { $0.id == VrataProduct.annualID }
    }

    /// The monthly product.
    var monthlyProduct: Product? {
        products.first { $0.id == VrataProduct.monthlyID }
    }

    // MARK: Purchase State

    var purchaseInProgress: Bool = false
    var purchaseError: String?
    var productsLoaded: Bool = false

    // Keep for backward compat
    var isLoading: Bool { !productsLoaded && products.isEmpty }
    var errorMessage: String? { purchaseError }

    // MARK: - Lifecycle

    private var transactionListener: Task<Void, Never>?

    init() {
        transactionListener = listenForTransactions()

        Task {
            await loadProducts()
            await updateSubscriptionStatus()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Products

    @MainActor
    func loadProducts() async {
        do {
            let storeProducts = try await Product.products(for: VrataProduct.allIDs)
            // Sort: annual first (better value)
            products = storeProducts.sorted { a, _ in
                a.id == VrataProduct.annualID
            }
            productsLoaded = true
            print("StoreManager: Loaded \(products.count) products")
        } catch {
            print("StoreManager: Failed to load products: \(error)")
            productsLoaded = true
        }
    }

    // MARK: - Purchase

    @MainActor
    func purchase(_ product: Product) async {
        purchaseInProgress = true
        purchaseError = nil
        defer { purchaseInProgress = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await updateSubscriptionStatus()

            case .userCancelled:
                break

            case .pending:
                purchaseError = "Purchase is pending approval."

            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    // MARK: - Restore Purchases

    @MainActor
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updateSubscriptionStatus()
        } catch {
            purchaseError = "Restore failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Subscription Status

    @MainActor
    func updateSubscriptionStatus() async {
        var foundActive = false

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }

            if VrataProduct.allIDs.contains(transaction.productID) {
                if transaction.revocationDate == nil {
                    foundActive = true
                    activeProductID = transaction.productID

                    if let expirationDate = transaction.expirationDate {
                        let formatter = DateFormatter()
                        formatter.dateStyle = .medium
                        renewalInfo = "Renews \(formatter.string(from: expirationDate))"
                    }
                }
            }
        }

        isPremium = foundActive
        if !foundActive {
            activeProductID = nil
            renewalInfo = ""
        }
    }

    // MARK: - Private

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                await transaction.finish()
                await self?.updateSubscriptionStatus()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

// MARK: - Errors

enum StoreError: LocalizedError {
    case failedVerification

    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return "Transaction verification failed."
        }
    }
}
