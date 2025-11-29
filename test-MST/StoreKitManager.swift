//
//  StoreKitManager.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import Foundation
import StoreKit

@available(iOS 15.0, *)
class StoreKitManager {
    static let shared = StoreKitManager()
    
    // Product IDs для подписок (должны совпадать с конфигурацией в StoreKit Configuration)
    private let monthlyProductID = "com.testmst.subscription.monthly"
    private let yearlyProductID = "com.testmst.subscription.yearly"
    
    private var products: [Product] = []
    private var updateListenerTask: Task<Void, Error>?
    
    private init() {
        // Начинаем слушать обновления транзакций
        updateListenerTask = listenForTransactions()
        
        // Загружаем продукты при инициализации
        Task {
            await requestProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // Запрос продуктов из App Store
    @MainActor
    func requestProducts() async {
        do {
            let productIDs = [monthlyProductID, yearlyProductID]
            let storeProducts = try await Product.products(for: productIDs)
            
            self.products = storeProducts.sorted { $0.price < $1.price }
        } catch {
            print("Failed to load products: \(error)")
        }
    }
    
    // Получить продукты
    func getProducts() -> [Product] {
        return products
    }
    
    // Покупка подписки
    @MainActor
    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            
            // Обновляем статус подписки
            await transaction.finish()
            await updateSubscriptionStatus()
            
            return transaction
        case .userCancelled, .pending:
            return nil
        @unknown default:
            return nil
        }
    }
    
    // Проверка статуса подписки
    @MainActor
    func checkSubscriptionStatus() async {
        await updateSubscriptionStatus()
    }
    
    // Обновление статуса подписки
    @MainActor
    private func updateSubscriptionStatus() async {
        var isSubscribed = false
        var subscriptionType: SubscriptionType = .none
        
        // Проверяем текущие подписки
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                
                if transaction.productID == monthlyProductID {
                    isSubscribed = true
                    subscriptionType = .monthly
                } else if transaction.productID == yearlyProductID {
                    isSubscribed = true
                    subscriptionType = .yearly
                }
            } catch {
                print("Failed to verify transaction: \(error)")
            }
        }
        
        // Обновляем SubscriptionManager
        if isSubscribed {
            SubscriptionManager.shared.purchaseSubscription(type: subscriptionType)
        } else {
            SubscriptionManager.shared.cancelSubscription()
        }
    }
    
    // Слушатель транзакций
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await transaction.finish()
                    await self.updateSubscriptionStatus()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }
    
    // Проверка верификации транзакции
    func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
    
    enum StoreError: Error {
        case failedVerification
    }
}

