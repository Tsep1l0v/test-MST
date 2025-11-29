//
//  OnboardingViewController.swift
//  test-MST
//
//  Created by Дмитрий Цепилов on 29.11.2025.
//

import UIKit

class OnboardingViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let pageControl = UIPageControl()
    
    private var currentPage = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // ScrollView setup
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Page Control
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        pageControl.numberOfPages = 2
        pageControl.currentPage = 0
        pageControl.pageIndicatorTintColor = .systemGray4
        pageControl.currentPageIndicatorTintColor = .systemBlue
        view.addSubview(pageControl)
        
        // Create pages
        createPage1()
        createPage2()
        
        // Continue Button
        let continueButton = UIButton(type: .system)
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.setTitle("Продолжить", for: .normal)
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
            scrollView.bottomAnchor.constraint(equalTo: pageControl.topAnchor, constant: -20),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.heightAnchor.constraint(equalTo: scrollView.heightAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, multiplier: 2),
            
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: continueButton.topAnchor, constant: -30),
            
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            continueButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    private func createPage1() {
        let pageView = UIView()
        pageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(pageView)
        
        let emojiLabel = UILabel()
        emojiLabel.text = "🧠"
        emojiLabel.font = .systemFont(ofSize: 80)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        pageView.addSubview(emojiLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Расширяйте кругозор"
        titleLabel.font = .systemFont(ofSize: 32, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        pageView.addSubview(titleLabel)
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = "Узнавайте что-то новое каждый день"
        descriptionLabel.font = .systemFont(ofSize: 18, weight: .regular)
        descriptionLabel.textAlignment = .center
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        pageView.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            pageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            pageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            pageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            pageView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            emojiLabel.centerXAnchor.constraint(equalTo: pageView.centerXAnchor),
            emojiLabel.topAnchor.constraint(equalTo: pageView.topAnchor, constant: 100),
            
            titleLabel.centerXAnchor.constraint(equalTo: pageView.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: pageView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: pageView.trailingAnchor, constant: -20),
            
            descriptionLabel.centerXAnchor.constraint(equalTo: pageView.centerXAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: pageView.leadingAnchor, constant: 40),
            descriptionLabel.trailingAnchor.constraint(equalTo: pageView.trailingAnchor, constant: -40)
        ])
    }
    
    private func createPage2() {
        let pageView = UIView()
        pageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(pageView)
        
        let emojiLabel = UILabel()
        emojiLabel.text = "📚"
        emojiLabel.font = .systemFont(ofSize: 80)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        pageView.addSubview(emojiLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Тысячи интересных фактов"
        titleLabel.font = .systemFont(ofSize: 32, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        pageView.addSubview(titleLabel)
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = "Наука, история, искусство и многое другое"
        descriptionLabel.font = .systemFont(ofSize: 18, weight: .regular)
        descriptionLabel.textAlignment = .center
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        pageView.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            pageView.leadingAnchor.constraint(equalTo: contentView.subviews[0].trailingAnchor),
            pageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            pageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            pageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            pageView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            emojiLabel.centerXAnchor.constraint(equalTo: pageView.centerXAnchor),
            emojiLabel.topAnchor.constraint(equalTo: pageView.topAnchor, constant: 100),
            
            titleLabel.centerXAnchor.constraint(equalTo: pageView.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: pageView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: pageView.trailingAnchor, constant: -20),
            
            descriptionLabel.centerXAnchor.constraint(equalTo: pageView.centerXAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: pageView.leadingAnchor, constant: 40),
            descriptionLabel.trailingAnchor.constraint(equalTo: pageView.trailingAnchor, constant: -40)
        ])
    }
    
    @objc private func continueTapped() {
        if currentPage < pageControl.numberOfPages - 1 {
            // Переключаем на следующую страницу
            currentPage += 1
            let offset = CGFloat(currentPage) * scrollView.frame.width
            scrollView.setContentOffset(CGPoint(x: offset, y: 0), animated: true)
            pageControl.currentPage = currentPage
        } else {
            // Последняя страница - переходим на paywall
            SubscriptionManager.shared.hasSeenOnboarding = true
            
            // Переходим на paywall через изменение rootViewController
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                let paywallVC = PaywallViewController()
                sceneDelegate.window?.rootViewController = paywallVC
                sceneDelegate.window?.makeKeyAndVisible()
            }
        }
    }
}

extension OnboardingViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageIndex = round(scrollView.contentOffset.x / scrollView.frame.width)
        let newPage = Int(pageIndex)
        if newPage != currentPage {
            currentPage = newPage
            pageControl.currentPage = currentPage
        }
    }
}

