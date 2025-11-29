//
//  SceneDelegate.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)
        
        // Определяем начальный экран в зависимости от состояния подписки
        let initialViewController: UIViewController
        
        if SubscriptionManager.shared.hasActiveSubscription {
            // Если есть подписка, показываем главный экран
            let mainVC = MainViewController()
            let navController = UINavigationController(rootViewController: mainVC)
            initialViewController = navController
        } else if SubscriptionManager.shared.hasSeenOnboarding {
            // Если видели онбординг, но нет подписки, показываем paywall
            initialViewController = PaywallViewController()
        } else {
            // Первый запуск - показываем онбординг
            initialViewController = OnboardingViewController()
        }
        
        window?.rootViewController = initialViewController
        window?.makeKeyAndVisible()
    }


}

