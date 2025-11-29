//
//  MainViewController.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import UIKit

struct FactsData: Codable {
    let sections: [FactSection]
}

struct FactSection: Codable {
    let name: String
    let facts: [String]
}

class MainViewController: UIViewController {
    
    private var freeFacts: [String] = []
    private var premiumFacts: [String] = []
    
    private var currentFactIndex = 0
    private var displayedFacts: [String] = []
    
    private let factCardView = UIView()
    private let factLabel = UILabel()
    private let nextButton = UIButton(type: .system)
    private let subscriptionStatusLabel = UILabel()
    private let buySubscriptionButton = UIButton(type: .system)
    
    private let lastFactIndexKey = "lastFactIndex"
    private let lastFactSubscriptionKey = "lastFactSubscriptionType"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadFactsFromJSON()
        loadFacts()
        restoreLastFact()
        displayCurrentFact()
        
        // Слушаем уведомление о покупке подписки
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSubscriptionPurchased),
            name: NSNotification.Name("SubscriptionPurchased"),
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func handleSubscriptionPurchased() {
        loadFacts()
        restoreLastFact()
        displayCurrentFact()
    }
    
    private func loadFactsFromJSON() {
        guard let url = Bundle.main.url(forResource: "facts", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let factsData = try? JSONDecoder().decode(FactsData.self, from: data) else {
            // Fallback на базовые факты, если JSON не загрузился
            freeFacts = ["Осьминог имеет три сердца.", "Банан — это ягода, а клубника — нет."]
            premiumFacts = freeFacts
            return
        }
        
        // Бесплатные факты - первые 10 фактов из первого раздела
        if let firstSection = factsData.sections.first {
            freeFacts = Array(firstSection.facts.prefix(10))
        }
        
        // Премиум факты - все факты из всех разделов
        premiumFacts = factsData.sections.flatMap { $0.facts }
    }
    
    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground
        
        // Navigation bar
        title = "Случайный Факт"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Сброс",
            style: .plain,
            target: self,
            action: #selector(resetSubscription)
        )
        
        // Subscription status
        subscriptionStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        subscriptionStatusLabel.font = .systemFont(ofSize: 14, weight: .medium)
        subscriptionStatusLabel.textAlignment = .center
        subscriptionStatusLabel.textColor = .secondaryLabel
        view.addSubview(subscriptionStatusLabel)
        
        // Fact card
        factCardView.translatesAutoresizingMaskIntoConstraints = false
        factCardView.backgroundColor = .systemBackground
        factCardView.layer.cornerRadius = 16
        factCardView.layer.shadowColor = UIColor.black.cgColor
        factCardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        factCardView.layer.shadowRadius = 8
        factCardView.layer.shadowOpacity = 0.1
        view.addSubview(factCardView)
        
        // Fact label
        factLabel.translatesAutoresizingMaskIntoConstraints = false
        factLabel.font = .systemFont(ofSize: 20, weight: .regular)
        factLabel.textAlignment = .center
        factLabel.numberOfLines = 0
        factLabel.textColor = .label
        factCardView.addSubview(factLabel)
        
        // Next button
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        nextButton.setTitle("Следующий факт", for: .normal)
        nextButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        nextButton.backgroundColor = .systemBlue
        nextButton.setTitleColor(.white, for: .normal)
        nextButton.layer.cornerRadius = 12
        nextButton.addTarget(self, action: #selector(nextFactTapped), for: .touchUpInside)
        view.addSubview(nextButton)
        
        // Buy subscription button (показывается только если нет подписки)
        buySubscriptionButton.translatesAutoresizingMaskIntoConstraints = false
        buySubscriptionButton.setTitle("Купить подписку", for: .normal)
        buySubscriptionButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        buySubscriptionButton.backgroundColor = .systemGreen
        buySubscriptionButton.setTitleColor(.white, for: .normal)
        buySubscriptionButton.layer.cornerRadius = 12
        buySubscriptionButton.addTarget(self, action: #selector(buySubscriptionTapped), for: .touchUpInside)
        buySubscriptionButton.isHidden = true
        view.addSubview(buySubscriptionButton)
        
        NSLayoutConstraint.activate([
            subscriptionStatusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            subscriptionStatusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            subscriptionStatusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Fact card по центру экрана
            factCardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            factCardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            factCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            factCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            factCardView.heightAnchor.constraint(greaterThanOrEqualToConstant: 200),
            
            factLabel.topAnchor.constraint(equalTo: factCardView.topAnchor, constant: 30),
            factLabel.leadingAnchor.constraint(equalTo: factCardView.leadingAnchor, constant: 20),
            factLabel.trailingAnchor.constraint(equalTo: factCardView.trailingAnchor, constant: -20),
            factLabel.bottomAnchor.constraint(equalTo: factCardView.bottomAnchor, constant: -30),
            
            // Кнопка ниже карточки
            nextButton.topAnchor.constraint(equalTo: factCardView.bottomAnchor, constant: 30),
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            nextButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Кнопка покупки подписки (ниже кнопки следующего факта)
            buySubscriptionButton.topAnchor.constraint(equalTo: nextButton.bottomAnchor, constant: 16),
            buySubscriptionButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buySubscriptionButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buySubscriptionButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    func loadFacts() {
        if SubscriptionManager.shared.hasActiveSubscription {
            displayedFacts = premiumFacts
            let subscriptionType = SubscriptionManager.shared.subscriptionType
            let typeText = subscriptionType == .yearly ? "Годовая" : "Месячная"
            subscriptionStatusLabel.text = "✨ Премиум подписка (\(typeText))"
            subscriptionStatusLabel.textColor = .systemGreen
            buySubscriptionButton.isHidden = true
        } else {
            displayedFacts = freeFacts
            subscriptionStatusLabel.text = "Бесплатная версия (ограниченный набор фактов)"
            subscriptionStatusLabel.textColor = .secondaryLabel
            buySubscriptionButton.isHidden = false
        }
    }
    
    func restoreLastFact() {
        // Проверяем, был ли сохранен индекс факта и совпадает ли тип подписки
        let savedIndex = UserDefaults.standard.integer(forKey: lastFactIndexKey)
        let savedSubscriptionType = UserDefaults.standard.string(forKey: lastFactSubscriptionKey) ?? ""
        
        let currentSubscriptionType: String
        if SubscriptionManager.shared.hasActiveSubscription {
            currentSubscriptionType = SubscriptionManager.shared.subscriptionType == .yearly ? "yearly" : "monthly"
        } else {
            currentSubscriptionType = "free"
        }
        
        // Восстанавливаем индекс только если тип подписки совпадает
        if savedSubscriptionType == currentSubscriptionType && savedIndex < displayedFacts.count {
            currentFactIndex = savedIndex
        } else {
            currentFactIndex = 0
        }
    }
    
    private func saveCurrentFact() {
        UserDefaults.standard.set(currentFactIndex, forKey: lastFactIndexKey)
        let subscriptionType: String
        if SubscriptionManager.shared.hasActiveSubscription {
            subscriptionType = SubscriptionManager.shared.subscriptionType == .yearly ? "yearly" : "monthly"
        } else {
            subscriptionType = "free"
        }
        UserDefaults.standard.set(subscriptionType, forKey: lastFactSubscriptionKey)
    }
    
    func displayCurrentFact() {
        guard !displayedFacts.isEmpty else { return }
        factLabel.text = displayedFacts[currentFactIndex]
        saveCurrentFact()
    }
    
    @objc private func nextFactTapped() {
        currentFactIndex += 1
        
        // Если дошли до конца, начинаем сначала
        if currentFactIndex >= displayedFacts.count {
            currentFactIndex = 0
        }
        
        // Сохраняем текущий индекс
        saveCurrentFact()
        
        // Анимация смены факта
        UIView.animate(withDuration: 0.2, animations: {
            self.factLabel.alpha = 0
        }) { _ in
            self.displayCurrentFact()
            UIView.animate(withDuration: 0.2) {
                self.factLabel.alpha = 1
            }
        }
    }
    
    @objc private func buySubscriptionTapped() {
        // Открываем paywall
        let paywallVC = PaywallViewController()
        paywallVC.modalPresentationStyle = .fullScreen
        present(paywallVC, animated: true)
    }
    
    @objc private func resetSubscription() {
        let alert = UIAlertController(
            title: "Сброс подписки",
            message: "Вы уверены, что хотите сбросить подписку? Это действие для тестирования.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Сбросить", style: .destructive) { _ in
            SubscriptionManager.shared.cancelSubscription()
            SubscriptionManager.shared.hasSeenOnboarding = false
            
            // Обновляем UI
            self.loadFacts()
            self.restoreLastFact()
            self.displayCurrentFact()
        })
        
        present(alert, animated: true)
    }
}

