# Quản Lý Chi Tiêu - Expense Tracker App

Flutter expense tracking application with Firebase integration, budget management, and notifications.

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── firebase_options.dart     # Firebase configuration
│
├── core/
│   ├── constants/           # App constants
│   ├── theme/               # App theming
│   └── utils/               # Helper utilities
│
├── models/                  # 1. Data Models
│   ├── user_model.dart
│   ├── category_model.dart  # Category (label only)
│   ├── budget_model.dart    # Budget (limit + period)
│   └── transaction_model.dart
│
├── repositories/            # 2. Data Access Layer
│   ├── user_repository.dart
│   ├── category_repository.dart
│   ├── budget_repository.dart
│   └── transaction_repository.dart
│
├── services/                # 3. Business Logic Layer
│   ├── auth_service.dart
│   ├── budget_service.dart      # Budget checking & alerts
│   ├── stats_service.dart
│   ├── app_notification_service.dart
│   ├── notification_service.dart
│   ├── firebase_service.dart
│   └── report_service.dart
│
├── controllers/             # 4. UI Logic & Coordination
│   ├── user_controller.dart
│   ├── category_controller.dart
│   ├── budget_controller.dart
│   └── transaction_controller.dart
│
├── views/                   # 5. UI Layer
│   ├── auth/                # Authentication screens
│   ├── home/                # Dashboard & widgets
│   ├── categories/          # Category management
│   ├── transactions/        # Transaction management
│   ├── reports/             # Reports & budget views
│   └── setting/             # Settings screens
│
├── routes/                  # Navigation routing
└── widgets/                 # Global reusable widgets

```

## Architecture Pattern

**Clean Architecture** with clear separation of concerns:

1. **Models** - Pure data classes
2. **Repositories** - Abstract data layer (Firestore)
3. **Services** - Business logic & calculations
4. **Controllers** - UI logic & state management (ChangeNotifier)
5. **Views** - Flutter UI (StatelessWidget / StatefulWidget)

## Key Features

- ✅ User authentication (Firebase Auth)
- ✅ Category management (labels only)
- ✅ Budget management with limits and periods
- ✅ Transaction tracking
- ✅ Budget notifications when overspent
- ✅ Spending reports and statistics
- ✅ Initial balance setup for new users
- ✅ User-specific data isolation

## Database Structure

### Firestore Collections

```
users/
  {userId}/
    - name, email, phoneNumber, initialBalance, createdAt

categories/
  {categoryId}/
    - userId, name, createdAt, updatedAt

budgets/
  {budgetId}/
    - userId, categoryId (FK), limitAmount, period, createdAt, updatedAt

transactions/
  {transactionId}/
    - userId, categoryId, amount, date, note, createdAt

notifications/ (Shared)
  {notificationId}/
    - userId, type, categoryName, message, read, createdAt
```

## Important Refactoring: Category vs Budget Separation

Previously, `CategoryModel` contained both:

- Label concept: `name`
- Budget concept: `limitAmount`, `period`

This was refactored into:

- **CategoryModel**: Only `id, userId, name, createdAt, updatedAt`
- **BudgetModel**: New model with `id, userId, categoryId (FK), limitAmount, period, createdAt, updatedAt`

**Why?** Clean separation of concerns:

- Category = labeling/tagging expenses
- Budget = spending limit configuration per category
- One category can have one budget (or none)
- Each budget references exactly one category

## Getting Started

```bash
flutter pub get
flutter run
```

## Dependencies

- firebase_auth: Authentication
- cloud_firestore: Database
- firebase_database: Real-time data
- provider: State management
- flutter_local_notifications: Push notifications
- intl: Internationalization
- And more (see pubspec.yaml)
