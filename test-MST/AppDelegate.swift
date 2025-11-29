//
//  AppDelegate.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Проверяем статус подписки через StoreKit при запуске
        if #available(iOS 15.0, *) {
            Task {
                await StoreKitManager.shared.checkSubscriptionStatus()
            }
        }
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }


}

