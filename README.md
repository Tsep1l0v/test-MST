# Случайный Факт - Тестовое задание



## 🏗️ Архитектура

Приложение использует **MVC (Model-View-Controller)** архитектуру:

- **Model**: `SubscriptionManager`, `StoreKitManager`, `FactsData` (JSON)
- **View**: `OnboardingViewController`, `PaywallViewController`, `MainViewController`
- **Controller**: Управление логикой и навигацией через `SceneDelegate`

### Основные компоненты:

1. **SubscriptionManager** - Управление состоянием подписки через UserDefaults
2. **StoreKitManager** - Интеграция с StoreKit 2 для реальных покупок подписок
3. **FactsData** - Структура для парсинга JSON с фактами

## 📂 Структура проекта

```
test-MST/
├── test-MST/
│   ├── AppDelegate.swift          # Точка входа приложения
│   ├── SceneDelegate.swift        # Управление навигацией и жизненным циклом
│   │
│   ├── Models/
│   │   ├── SubscriptionManager.swift    # Управление подпиской (UserDefaults)
│   │   └── StoreKitManager.swift        # Интеграция StoreKit 2
│   │
│   ├── Views/
│   │   ├── OnboardingViewController.swift   # Онбординг (2 экрана)
│   │   ├── PaywallViewController.swift     # Экран подписки
│   │   └── MainViewController.swift        # Главный экран с фактами
│   │
│   ├── Resources/
│   │   ├── facts.json              # JSON файл с фактами (270+ фактов)
│   │   └── Assets.xcassets/         # Иконки и ресурсы
│   │
│   └── Info.plist
│
└── README.md
```

## 🎯 Основные функции

- ✅ Онбординг с двумя экранами
- ✅ Paywall с двумя вариантами подписки (Месяц/Год)
- ✅ Интеграция StoreKit 2 для тестирования покупок
- ✅ Загрузка фактов из JSON файла
- ✅ Сохранение последней показанной цитаты
- ✅ Разделение на бесплатные и премиум факты

## 🚀 Что можно улучшить при большем времени

- [ ] Добавить категории фактов с фильтрацией
- [ ] Добавить избранные факты
- [ ] Добавить поиск по фактам
- [ ] Добавить push-уведомления с ежедневным фактом
- [ ] Добавить статистику (сколько фактов просмотрено)
- [ ] Добавить темную тему (Dark Mode)



