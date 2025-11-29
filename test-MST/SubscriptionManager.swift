//
//  SubscriptionManager.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import Foundation

enum SubscriptionType {
    case none
    case monthly
    case yearly
}

class SubscriptionManager {
    static let shared = SubscriptionManager()
    
    private let subscriptionKey = "hasActiveSubscription"
    private let subscriptionTypeKey = "subscriptionType"
    private let hasSeenOnboardingKey = "hasSeenOnboarding"
    
    private init() {}
    
    // Проверка, видел ли пользователь онбординг
    var hasSeenOnboarding: Bool {
        get {
            return UserDefaults.standard.bool(forKey: hasSeenOnboardingKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hasSeenOnboardingKey)
        }
    }
    
    // Проверка активной подписки
    var hasActiveSubscription: Bool {
        return UserDefaults.standard.bool(forKey: subscriptionKey)
    }
    
    // Получить тип подписки
    var subscriptionType: SubscriptionType {
        guard hasActiveSubscription else { return .none }
        let typeString = UserDefaults.standard.string(forKey: subscriptionTypeKey) ?? ""
        switch typeString {
        case "monthly":
            return .monthly
        case "yearly":
            return .yearly
        default:
            return .none
        }
    }
    
    // Покупка подписки
    func purchaseSubscription(type: SubscriptionType) {
        UserDefaults.standard.set(true, forKey: subscriptionKey)
        let typeString: String
        switch type {
        case .monthly:
            typeString = "monthly"
        case .yearly:
            typeString = "yearly"
        case .none:
            typeString = ""
        }
        UserDefaults.standard.set(typeString, forKey: subscriptionTypeKey)
    }
    
    // Отмена подписки (для тестирования)
    func cancelSubscription() {
        UserDefaults.standard.set(false, forKey: subscriptionKey)
        UserDefaults.standard.removeObject(forKey: subscriptionTypeKey)
    }
}

