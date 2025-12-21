# Kiến Trúc Ứng Dụng Quản Lý Chi Tiêu

## 📋 Tổng Quan

Ứng dụng **Quản Lý Chi Tiêu** là một ứng dụng Flutter được xây dựng với kiến trúc **Layered Architecture** kết hợp với **Repository Pattern** và **Service/Controller Pattern**. Ứng dụng sử dụng Firebase làm backend chính và Provider để quản lý trạng thái UI.

---

## 🏗️ Kiến Trúc Tổng Thể

```
┌─────────────────────────────────────┐
│        Views (UI Layer)             │
│  - Login, Home, Transactions, etc   │
└────────────────┬────────────────────┘
                 │
┌─────────────────────────────────────┐
│   Widgets / UI Components           │
└────────────────┬────────────────────┘
                 │
┌─────────────────────────────────────┐
│  Controllers (Business Logic)       │
│  - TransactionController            │
│  - BudgetController, etc            │
└────────────────┬────────────────────┘
                 │
┌─────────────────────────────────────┐
│  Services (Domain Logic)            │
│  - AuthService                      │
│  - BudgetService, StatsService      │
└────────────────┬────────────────────┘
                 │
┌─────────────────────────────────────┐
│  Repositories (Data Access)         │
│  - TransactionRepository            │
│  - UserRepository, etc              │
└────────────────┬────────────────────┘
                 │
┌─────────────────────────────────────┐
│  Models (Data Models)               │
│  - TransactionModel, UserModel      │
└────────────────┬────────────────────┘
                 │
┌─────────────────────────────────────┐
│  Firebase Backend                   │
│  - Firestore (Database)             │
│  - Firebase Auth                    │
│  - Firebase Analytics               │
└─────────────────────────────────────┘
```

---

## 📁 Cấu Trúc Thư Mục

```
lib/
├── main.dart                      # Entry point, khởi tạo Firebase, Setup Provider
├── firebase_options.dart          # Cấu hình Firebase
│
├── models/                        # Data Models
│   ├── user_model.dart           # Model cho User
│   ├── transaction_model.dart    # Model cho Giao dịch
│   ├── category_model.dart       # Model cho Danh mục
│   └── budget_model.dart         # Model cho Ngân sách
│
├── repositories/                 # Data Access Layer
│   ├── user_repository.dart      # CRUD operations cho User
│   ├── transaction_repository.dart # CRUD operations cho Transactions
│   ├── category_repository.dart  # CRUD operations cho Categories
│   └── budget_repository.dart    # CRUD operations cho Budgets
│
├── controllers/                  # Business Logic Layer
│   ├── user_controller.dart      # Logic xử lý User
│   ├── transaction_controller.dart # Logic xử lý Transactions
│   ├── budget_controller.dart    # Logic xử lý Budgets
│   ├── category_controller.dart  # Logic xử lý Categories
│   └── transaction_detail_controller.dart
│
├── services/                     # Domain Logic & External Services
│   ├── auth_service.dart         # Quản lý xác thực
│   ├── notification_service.dart # Push notifications
│   ├── app_notification_service.dart # In-app notifications
│   ├── budget_service.dart       # Logic ngân sách
│   ├── stats_service.dart        # Tính toán thống kê
│   ├── report_service.dart       # Tạo báo cáo
│   └── firebase_service.dart     # Firebase utilities
│
├── views/                        # UI Layer (Screens)
│   ├── auth/                     # Authentication screens
│   │   ├── login_view.dart
│   │   └── initial_balance_view.dart
│   ├── home/
│   │   └── home_view.dart
│   ├── transactions/
│   │   ├── transaction_list_view.dart
│   │   └── add_transaction_view.dart
│   ├── categories/
│   │   └── category_management_view.dart
│   ├── reports/
│   │   └── reports_view.dart
│   └── setting/
│       └── settings_view.dart
│
├── widgets/                      # Reusable UI Components
│   ├── custom_buttons.dart
│   ├── transaction_item.dart
│   └── ... (other widgets)
│
├── routes/                       # Navigation/Routing
│   └── app_routes.dart
│
└── core/                         # Core utilities
    ├── constants/                # App constants
    ├── theme/                    # Theme & styling
    └── utils/                    # Helper functions
```

---

## 🔄 Luồng Dữ Liệu (Data Flow)

### Ví dụ: Thêm Giao Dịch Chi Tiêu

```
┌──────────────────────────────────────────────────────────────┐
│ 1. UI Layer (View)                                           │
│    User nhập thông tin và bấm "Thêm"                       │
└─────────────────────────┬──────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────────────┐
│ 2. Controller Layer                                          │
│    TransactionController.addExpense()                       │
│    - Validate input                                         │
│    - Call BudgetService to check budget                    │
│    - Call StatsService for calculations                    │
└─────────────────────────┬──────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────────────┐
│ 3. Service Layer                                             │
│    - BudgetService: Check if expense exceeds budget        │
│    - StatsService: Calculate totals                        │
│    - NotificationService: Trigger notifications if needed  │
└─────────────────────────┬──────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────────────┐
│ 4. Repository Layer                                          │
│    TransactionRepository.add(model)                         │
│    - Convert model to Firestore document                    │
│    - Save to Firestore                                      │
└─────────────────────────┬──────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────────────┐
│ 5. Data Source (Firebase)                                    │
│    - Firestore stores transaction document                  │
│    - Server timestamp added automatically                   │
└──────────────────────────────────────────────────────────────┘
```

---

## 🎯 Các Lớp Kiến Trúc Chi Tiết

### 1️⃣ **Models Layer** (`/models`)

**Mục đích:** Định nghĩa các cấu trúc dữ liệu

**Đặc điểm:**

- Contain data structures `TransactionModel`, `UserModel`, `CategoryModel`, `BudgetModel`
- Bao gồm factory constructors từ Firestore documents (`fromDoc`)
- Bao gồm method `toMap()` để chuyển đổi sang Map (cho Firebase)
- Immutable (sử dụng `const`)

**Ví dụ:**

```dart
class TransactionModel {
  final String id;
  final String userId;
  final String type; // 'expense' | 'income'
  final num amount;
  final String? categoryId;
  final DateTime date;
  final String? note;

  factory TransactionModel.fromDoc(DocumentSnapshot doc) { ... }
  Map<String, dynamic> toMap() { ... }
}
```

---

### 2️⃣ **Repositories Layer** (`/repositories`)

**Mục đích:** Cấp trừu tượng hoá truy cập dữ liệu (Data Access)

**Đặc điểm:**

- Tách biệt logic truy cập dữ liệu khỏi business logic
- Hỗ trợ CRUD operations (Create, Read, Update, Delete)
- Cung cấp cả `Future<T>` (one-time) và `Stream<T>` (real-time) queries
- Độc lập với UI, có thể test được

**Trách nhiệm:**

- `add()` - Thêm dữ liệu mới
- `update()` - Cập nhật dữ liệu
- `delete()` - Xóa dữ liệu
- `getById()` - Lấy một item
- `watchByDateRange()` - Real-time queries với filters

**Ví dụ:**

```dart
class TransactionRepository {
  TransactionRepository(this.db);
  final FirebaseFirestore db;

  Future<String> add(TransactionModel t) async { ... }
  Future<void> update(String id, Map<String, dynamic> patch) async { ... }
  Stream<List<TransactionModel>> watchByDateRange(...) { ... }
}
```

---

### 3️⃣ **Services Layer** (`/services`)

**Mục đích:** Xử lý business logic, domain logic, và tích hợp các dịch vụ bên ngoài

**Các Service chính:**

#### **AuthService**

- Quản lý xác thực người dùng
- Hỗ trợ: Email/Password, Google Sign-in, Facebook Sign-in
- Methods: `signIn()`, `signUp()`, `signOut()`, `watchCurrentUser()`
- Cung cấp streams để theo dõi trạng thái auth

#### **BudgetService**

- Quản lý ngân sách chi tiêu
- Kiểm tra xem chi tiêu có vượt ngân sách không
- Tính toán ngân sách còn lại

#### **StatsService**

- Tính toán thống kê (tổng chi, tổng thu, etc.)
- Hỗ trợ các khoảng thời gian khác nhau (ngày, tuần, tháng, năm)
- Tính toán so sánh với kỳ trước

#### **NotificationService & AppNotificationService**

- `NotificationService`: Push notifications (FCM)
- `AppNotificationService`: In-app notifications, local storage

---

### 4️⃣ **Controllers Layer** (`/controllers`)

**Mục đích:** Xử lý business logic và điều phối giữa UI, Services, và Repositories

**Đặc điểm:**

- Chứa business logic chính
- Orchestrate giữa nhiều services và repositories
- Validate input
- Xử lý errors
- Cung cấp methods cho Views gọi

**Các Controllers:**

#### **TransactionController**

- `addExpense()` - Thêm giao dịch chi
- `addIncome()` - Thêm giao dịch thu
- `updateTransaction()` - Cập nhật giao dịch
- `deleteTransaction()` - Xóa giao dịch
- Theo dõi ngân sách và gửi thông báo

#### **BudgetController**

- Quản lý ngân sách theo danh mục
- Cảnh báo khi vượt ngân sách

#### **CategoryController**

- Quản lý danh mục chi tiêu

#### **UserController**

- Quản lý thông tin người dùng
- Update profile, initial balance

---

### 5️⃣ **Views Layer** (`/views`)

**Mục đích:** Hiển thị UI và tương tác với người dùng

**Cấu trúc:**

```
views/
├── auth/
│   ├── login_view.dart        # Đăng nhập
│   └── initial_balance_view.dart # Set up số dư ban đầu
├── home/
│   └── home_view.dart         # Trang chủ chính
├── transactions/
│   ├── transaction_list_view.dart
│   └── add_transaction_view.dart
├── categories/
│   └── category_management_view.dart
├── reports/
│   └── reports_view.dart
└── setting/
    └── settings_view.dart
```

**Đặc điểm:**

- Stateless/Stateful Widgets
- Gọi Controllers để xử lý logic
- Không chứa business logic phức tạp
- Sử dụng StreamBuilder/FutureBuilder cho async data
- Responsive design

---

### 6️⃣ **Widgets Layer** (`/widgets`)

**Mục đích:** Reusable UI components

**Ví dụ:**

- `TransactionItem` - Widget hiển thị một giao dịch
- `CustomButtons` - Các button tuỳ chỉnh
- Các dialog, bottom sheet reusable

---

### 7️⃣ **Core Layer** (`/core`)

**Mục đích:** Utilities, constants, themes

```
core/
├── constants/      # App constants, màu sắc, số liệu cố định
├── theme/         # Theme và styling (AppTheme, etc.)
└── utils/         # Helper functions (formatters, validators, etc.)
```

---

## 🔌 Tích Hợp Firebase

### Backend Services:

1. **Firebase Auth** - Xác thực người dùng
2. **Cloud Firestore** - Database NoSQL real-time
3. **Firebase Analytics** - Theo dõi sự kiện người dùng
4. **Firebase Database** (có thể dùng thay cho Firestore)
5. **Firebase Notifications** - Push notifications

### Firestore Collections:

```
users/
  {userId}
    - email
    - displayName
    - initialBalance
    - currency
    - createdAt

transactions/
  {transactionId}
    - userId
    - type (expense/income)
    - amount
    - categoryId
    - date
    - note
    - createdAt

categories/
  {categoryId}
    - userId
    - name
    - icon
    - color

budgets/
  {budgetId}
    - userId
    - categoryId
    - period
    - limit
    - createdAt
```

---

## 📦 State Management

**Sử dụng:** Provider Package

### Cách sử dụng:

1. `ChangeNotifierProvider.value()` - Cung cấp service global
2. `StreamBuilder` - Listen streams từ Firestore
3. `FutureBuilder` - Handle async operations

**Ví dụ:**

```dart
// main.dart
ChangeNotifierProvider.value(
  value: appNotificationService,
  child: MaterialApp(...),
)
```

---

## 🔐 Authentication Flow

### AuthGate Widget:

```
AuthGate
├── Kiểm tra authState stream
├── Nếu chưa login → LoginView
├── Nếu login + có initialBalance → HomeView
└── Nếu login + chưa có initialBalance → InitialBalanceView
```

### Supported Auth Methods:

- Email & Password
- Google Sign-in
- Facebook Sign-in

---

## 🔔 Notification System

### 1. Push Notifications (`NotificationService`)

- Sử dụng FCM (Firebase Cloud Messaging)
- Gửi thông báo khi vượt ngân sách

### 2. In-App Notifications (`AppNotificationService`)

- Hiển thị thông báo trong ứng dụng
- Lưu vào `SharedPreferences`
- Hữu ích cho feedback ngay lập tức

---

## 📊 Luồng Tính Toán Thống Kê

**StatsService:**

- Nhận transaction list và khoảng thời gian
- Tính tổng chi (expense) theo danh mục
- Tính tổng thu (income)
- So sánh với kỳ trước
- Hiển thị chart

---

## ✅ Design Patterns Được Sử Dụng

### 1. **Repository Pattern**

- Tách biệt data access logic
- Dễ test, dễ mock

### 2. **Service Pattern**

- Chứa business logic
- Có thể inject vào controllers

### 3. **Factory Pattern**

- `TransactionModel.fromDoc()` - Parse Firestore doc

### 4. **Stream Pattern**

- Real-time data updates từ Firestore
- `watchByDateRange()`, `watchCurrentUser()`

### 5. **Provider Pattern**

- State management
- Dependency injection

### 6. **Builder Pattern**

- `StreamBuilder`, `FutureBuilder` trong Views

---

## 🎨 Localization & Theming

- **Localization:** `intl` package, hỗ trợ Tiếng Việt
- **Theme:** Material 3, seed color: Teal

---

## 🚀 Best Practices trong Architecture

✅ **Separation of Concerns** - Mỗi lớp có trách nhiệm rõ ràng
✅ **Dependency Injection** - Controllers/Services receive dependencies qua constructor
✅ **Error Handling** - Try-catch ở Service layer
✅ **Async/Await** - Xử lý bất đồng bộ rõ ràng
✅ **Real-time Data** - Streams từ Firestore cho live updates
✅ **Immutability** - Models là const
✅ **Single Responsibility** - Repositories chỉ xử lý data, Services xử lý logic

---

## 📈 Extensibility

Kiến trúc này dễ mở rộng:

- Thêm feature mới: Tạo model, repository, service, controller, view
- Thay đổi data source: Chỉ cần sửa Repository
- Thêm business logic: Thêm methods ở Controller/Service

---

## 🔍 Summary

Kiến trúc này là một **Layered Architecture** tiêu chuẩn được tối ưu hoá cho Flutter + Firebase:

- **Clean & Organized** - Mỗi file có mục đích rõ ràng
- **Testable** - Có thể unit test từng layer
- **Maintainable** - Dễ sửa lỗi, dễ bảo trì
- **Scalable** - Dễ thêm feature mới
- **Real-time** - Tích hợp tốt với Firestore streams
- **State Managed** - Sử dụng Provider để quản lý state hiệu quả

Ứng dụng này có thể mở rộng thêm features như:

- Báo cáo nâng cao (PDF export, Charts)
- Shared budgets (nhiều người)
- Recurring transactions
- Budget forecasting
- Multi-currency support
