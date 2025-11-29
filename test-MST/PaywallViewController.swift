//
//  PaywallViewController.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import UIKit
import StoreKit

class PaywallViewController: UIViewController {
    
    private var selectedSubscription: SubscriptionType = .monthly
    private var monthlyButton: UIButton!
    private var yearlyButton: UIButton!
    private var closeButton: UIButton!
    private var monthlyProduct: Product?
    private var yearlyProduct: Product?
    private var isLoading = false
    
    // Ссылки на элементы внутри кнопок для обновления
    private var monthlyTitleLabel: UILabel?
    private var monthlyPriceLabel: UILabel?
    private var monthlyCheckmark: UIImageView?
    private var yearlyTitleLabel: UILabel?
    private var yearlyPriceLabel: UILabel?
    private var yearlyCheckmark: UIImageView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCloseButton()
        loadProducts()
    }
    
    @MainActor
    private func loadProducts() {
        if #available(iOS 15.0, *) {
            Task {
                await StoreKitManager.shared.requestProducts()
                let products = StoreKitManager.shared.getProducts()
                
                for product in products {
                    if product.id.contains("monthly") {
                        monthlyProduct = product
                    } else if product.id.contains("yearly") {
                        yearlyProduct = product
                    }
                }
                
                // Обновляем цены на кнопках
                await MainActor.run {
                    self.updateButtonPrices()
                }
            }
        } 
    }
    
    private func updateButtonPrices() {
        // Обновляем цены из StoreKit
        if let monthlyProduct = monthlyProduct {
            let price = monthlyProduct.displayPrice
            monthlyPriceLabel?.text = price + "/месяц"
        }
        // Если продукт не загружен, оставляем "Загрузка..."
        
        if let yearlyProduct = yearlyProduct {
            let price = yearlyProduct.displayPrice
            yearlyPriceLabel?.text = price + "/год"
        }
        // Если продукт не загружен, оставляем "Загрузка..."
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Scrollable content
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Header
        let emojiLabel = UILabel()
        emojiLabel.text = "✨"
        emojiLabel.font = .systemFont(ofSize: 60)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(emojiLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Получите доступ к базе знаний"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = "Тысячи фактов на разные темы:\nнаука, история, искусство!"
        descriptionLabel.font = .systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textAlignment = .center
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(descriptionLabel)
        
        // Subscription options
        // Используем временные цены, они обновятся из StoreKit
        monthlyButton = createSubscriptionButton(
            title: "Месяц",
            price: "Загрузка...",
            period: "/месяц",
            type: .monthly,
            isSelected: true
        )
        contentView.addSubview(monthlyButton)
        
        yearlyButton = createSubscriptionButton(
            title: "Год",
            price: "Загрузка...",
            period: "/год",
            type: .yearly,
            isSelected: false,
            discount: "Скидка 45%"
        )
        contentView.addSubview(yearlyButton)
        
        // Continue Button
        let continueButton = UIButton(type: .system)
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.setTitle("Стать умнее", for: .normal)
        continueButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        continueButton.backgroundColor = .systemBlue
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.layer.cornerRadius = 12
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        view.addSubview(continueButton)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: continueButton.topAnchor, constant: -20),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            emojiLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            emojiLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            descriptionLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
            
            monthlyButton.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 40),
            monthlyButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            monthlyButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            monthlyButton.heightAnchor.constraint(equalToConstant: 80),
            
            yearlyButton.topAnchor.constraint(equalTo: monthlyButton.bottomAnchor, constant: 16),
            yearlyButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            yearlyButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            yearlyButton.heightAnchor.constraint(equalToConstant: 80),
            yearlyButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            continueButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    private func setupCloseButton() {
        // Создаем кнопку закрытия (изначально скрыта)
        closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .black
        closeButton.alpha = 0
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        // Показываем кнопку через 5 секунд
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            UIView.animate(withDuration: 0.3) {
                self.closeButton.alpha = 1.0
            }
        }
    }
    
    @objc private func closeTapped() {
        // Закрываем paywall и переходим на главный экран (без подписки)
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            let mainVC = MainViewController()
            let navController = UINavigationController(rootViewController: mainVC)
            sceneDelegate.window?.rootViewController = navController
            sceneDelegate.window?.makeKeyAndVisible()
        }
    }
    
    private func createSubscriptionButton(
        title: String,
        price: String,
        period: String,
        type: SubscriptionType,
        isSelected: Bool,
        discount: String? = nil
    ) -> UIButton {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tag = type == .monthly ? 1 : 2
        button.addTarget(self, action: #selector(subscriptionTapped(_:)), for: .touchUpInside)
        button.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 2
        updateButtonAppearance(button: button, isSelected: isSelected)
        
        // Content stack
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.isUserInteractionEnabled = false // Важно: отключаем взаимодействие для stackView
        button.addSubview(stackView)
        
        // Title and price
        let textStack = UIStackView()
        textStack.axis = .vertical
        textStack.alignment = .leading
        textStack.spacing = 4
        textStack.isUserInteractionEnabled = false // Отключаем взаимодействие
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = isSelected ? .systemBlue : .label
        titleLabel.isUserInteractionEnabled = false // Отключаем взаимодействие
        
        let priceLabel = UILabel()
        priceLabel.text = price + period
        priceLabel.font = .systemFont(ofSize: 14, weight: .regular)
        priceLabel.textColor = .secondaryLabel
        priceLabel.isUserInteractionEnabled = false // Отключаем взаимодействие
        
        // Сохраняем ссылки на элементы для обновления
        if type == .monthly {
            monthlyTitleLabel = titleLabel
            monthlyPriceLabel = priceLabel
        } else {
            yearlyTitleLabel = titleLabel
            yearlyPriceLabel = priceLabel
        }
        
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(priceLabel)
        
        stackView.addArrangedSubview(textStack)
        
        // Discount badge
        if let discount = discount {
            let discountLabel = UILabel()
            discountLabel.text = discount
            discountLabel.font = .systemFont(ofSize: 12, weight: .semibold)
            discountLabel.textColor = .white
            discountLabel.backgroundColor = .systemGreen
            discountLabel.layer.cornerRadius = 8
            discountLabel.clipsToBounds = true
            discountLabel.textAlignment = .center
            discountLabel.translatesAutoresizingMaskIntoConstraints = false
            discountLabel.isUserInteractionEnabled = false // Отключаем взаимодействие
            discountLabel.heightAnchor.constraint(equalToConstant: 24).isActive = true
            discountLabel.widthAnchor.constraint(equalToConstant: 80).isActive = true
            stackView.addArrangedSubview(discountLabel)
        }
        
        // Spacer
        let spacer = UIView()
        spacer.isUserInteractionEnabled = false // Отключаем взаимодействие
        stackView.addArrangedSubview(spacer)
        
        // Checkmark
        let checkmark = UIImageView(image: UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle"))
        checkmark.tintColor = isSelected ? .systemBlue : .systemGray4
        checkmark.translatesAutoresizingMaskIntoConstraints = false
        checkmark.isUserInteractionEnabled = false // Отключаем взаимодействие
        checkmark.widthAnchor.constraint(equalToConstant: 24).isActive = true
        checkmark.heightAnchor.constraint(equalToConstant: 24).isActive = true
        
        // Сохраняем ссылку на checkmark
        if type == .monthly {
            monthlyCheckmark = checkmark
        } else {
            yearlyCheckmark = checkmark
        }
        
        stackView.addArrangedSubview(checkmark)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
            stackView.centerYAnchor.constraint(equalTo: button.centerYAnchor)
        ])
        
        return button
    }
    
    private func updateButtonAppearance(button: UIButton, isSelected: Bool) {
        if isSelected {
            button.layer.borderColor = UIColor.systemBlue.cgColor
            button.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        } else {
            button.layer.borderColor = UIColor.systemGray4.cgColor
            button.backgroundColor = .systemBackground
        }
    }
    
    @objc private func buttonTouchDown(_ sender: UIButton) {
        // Визуальная обратная связь при нажатии
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
            sender.alpha = 0.8
        }
    }
    
    @objc private func buttonTouchUp(_ sender: UIButton) {
        // Возвращаем кнопку в исходное состояние
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
            sender.alpha = 1.0
        }
    }
    
    @objc private func subscriptionTapped(_ sender: UIButton) {
        // Update selected subscription
        if sender.tag == 1 {
            selectedSubscription = .monthly
        } else if sender.tag == 2 {
            selectedSubscription = .yearly
        }
        
        // Update buttons
        let isMonthlySelected = selectedSubscription == .monthly
        updateSubscriptionButton(monthlyButton, isSelected: isMonthlySelected)
        updateSubscriptionButton(yearlyButton, isSelected: !isMonthlySelected)
    }
    
    private func updateSubscriptionButton(_ button: UIButton, isSelected: Bool) {
        updateButtonAppearance(button: button, isSelected: isSelected)
        
        // Обновляем элементы напрямую через сохраненные ссылки
        // Используем tag для определения кнопки
        if button.tag == 1 {
            // Monthly button
            monthlyCheckmark?.image = UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            monthlyCheckmark?.tintColor = isSelected ? .systemBlue : .systemGray4
            monthlyTitleLabel?.textColor = isSelected ? .systemBlue : .label
        } else if button.tag == 2 {
            // Yearly button
            yearlyCheckmark?.image = UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            yearlyCheckmark?.tintColor = isSelected ? .systemBlue : .systemGray4
            yearlyTitleLabel?.textColor = isSelected ? .systemBlue : .label
        }
    }
    
    @objc private func continueTapped() {
        guard !isLoading else { return }
        
        if #available(iOS 15.0, *) {
            performStoreKitPurchase()
        } else {
            // Fallback для старых версий iOS - эмуляция покупки
            SubscriptionManager.shared.purchaseSubscription(type: selectedSubscription)
            navigateToMainScreen()
        }
    }
    
    @available(iOS 15.0, *)
    private func performStoreKitPurchase() {
        isLoading = true
        
        // Показываем индикатор загрузки
        let loadingAlert = UIAlertController(title: "Обработка покупки...", message: nil, preferredStyle: .alert)
        present(loadingAlert, animated: true)
        
        Task {
            do {
                let product: Product?
                if selectedSubscription == .monthly {
                    product = monthlyProduct ?? StoreKitManager.shared.getProducts().first { $0.id.contains("monthly") }
                } else {
                    product = yearlyProduct ?? StoreKitManager.shared.getProducts().first { $0.id.contains("yearly") }
                }
                
                guard let productToPurchase = product else {
                    await MainActor.run {
                        loadingAlert.dismiss(animated: true) {
                            // Если продукт не найден, используем эмуляцию
                            SubscriptionManager.shared.purchaseSubscription(type: self.selectedSubscription)
                            self.navigateToMainScreen()
                        }
                        self.isLoading = false
                    }
                    return
                }
                
                let transaction = try await StoreKitManager.shared.purchase(productToPurchase)
                
                await MainActor.run {
                    loadingAlert.dismiss(animated: true) {
                        if transaction != nil {
                            // Покупка успешна, переходим на главный экран
                            self.navigateToMainScreen()
                        } else {
                            self.showError("Покупка отменена")
                        }
                        self.isLoading = false
                    }
                }
            } catch {
                await MainActor.run {
                    loadingAlert.dismiss(animated: true) {
                        // При ошибке используем эмуляцию для тестирования
                        SubscriptionManager.shared.purchaseSubscription(type: self.selectedSubscription)
                        self.navigateToMainScreen()
                        self.isLoading = false
                    }
                }
            }
        }
    }
    
    private func navigateToMainScreen() {
        // Если paywall был открыт как модальное окно, закрываем его
        if presentingViewController != nil {
            dismiss(animated: true) {
                // Отправляем уведомление для обновления главного экрана
                NotificationCenter.default.post(name: NSNotification.Name("SubscriptionPurchased"), object: nil)
            }
        } else {
            // Если paywall был rootViewController, меняем его
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                let mainVC = MainViewController()
                let navController = UINavigationController(rootViewController: mainVC)
                sceneDelegate.window?.rootViewController = navController
                sceneDelegate.window?.makeKeyAndVisible()
            }
        }
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

