# CODIT - نظام إدارة مبيعات الذهب 💎

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.50.0-02569B?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?style=for-the-badge&logo=dart)
![BLoC](https://img.shields.io/badge/BLoC-Pattern-brightgreen?style=for-the-badge)
![Clean Architecture](https://img.shields.io/badge/Clean-Architecture-blue?style=for-the-badge)

نظام متكامل لإدارة مبيعات الذهب مع إدارة الموافقات والأقساط والدفعات

[العربية](#-المميزات) | [English](#-features)

</div>

---

## 📱 لمحة عن المشروع

**CODIT** هو نظام إدارة مبيعات احترافي مصمم خصيصاً لمحلات الذهب، يوفر:
- 🔖 إدارة الموافقات والطلبات (Approvals Management)
- 💰 إدارة الأقساط والدفعات (Installments & Payments)
- 📊 تقارير مالية تفصيلية
- 🌍 دعم كامل للغة العربية والإنجليزية
- 📱 واجهة مستخدم متجاوبة (Responsive Design)

---

## ✨ المميزات

### 🔖 نظام الموافقات (Approvals)
- **PageView أفقي** لعرض البطاقات بسلاسة
- **حالات متعددة**: قيد الانتظار | موافق عليه | مرفوض
- **تنبيهات ملونة**: تحذيرات وأخطاء مرئية
- **موافقة/رفض** مع Dialogs تأكيد
- معلومات تفصيلية عن المُوافقين والفروع

### 💰 نظام الأقساط والدفعات (Installments)
- **قائمة عقود** مع حالات (نشط، مكتمل، متأخر، ملغي)
- **Numpad احترافي** لإدخال المبلغ (0-9, ., ⌫)
- **تسجيل دفعات جزئية** أو كاملة
- **تتبع تاريخ الدفعات** الكامل
- **إشعارات نجاح** بعد كل عملية دفع

### 🏗️ البنية المعمارية
- **Clean Architecture** مع فصل واضح للطبقات
- **BLoC Pattern** لإدارة الحالة
- **Mock APIs** للتطوير والاختبار
- **Repository Pattern** للتجريد
- **Dependency Injection** مع GetIt

### 📱 Responsive Design
- 📱 **Mobile**: < 600px
- 📱 **Tablet**: 600-1200px
- 💻 **Desktop**: > 1200px
- تكيف تلقائي للتباعد والخطوط والأزرار

### 🌍 Localization
- 🇸🇦 **العربية** مع RTL كامل
- 🇬🇧 **الإنجليزية** مع LTR
- تبديل فوري بين اللغات
- جميع النصوص مترجمة

### 🚨 Exception Handling
11 نوع من الـ Exceptions:
```
NetworkException | TimeoutException | NoInternetException
ApiException | UnauthorizedException | ForbiddenException
NotFoundException | ValidationException | CacheException
ServerException | UnknownException
```

---

## 🎨 Screenshots

<div align="center">

| الموافقات | الأقساط | الدفع |
|-----------|---------|-------|
| ![Approvals](docs/screenshots/approvals.png) | ![Installments](docs/screenshots/installments.png) | ![Payment](docs/screenshots/payment.png) |

</div>

---

## 🛠️ التقنيات المستخدمة

### Core
- **Flutter** 3.50.0
- **Dart** 3.14.0

### State Management
- **flutter_bloc** ^8.1.3
- **bloc** ^8.1.2

### Navigation
- **go_router** ^13.0.0
- **app_links** ^3.5.0 (Deep Linking)

### Localization
- **flutter_localizations** (SDK)
- Custom LocaleCubit

### UI/UX
- **shimmer** ^3.0.0 (Loading states)
- Custom Luxury Theme

### Dependency Injection
- **get_it** ^7.6.4
- **injectable** ^2.3.2

### Data
- Mock APIs (Development)
- Repository Pattern

---

## 📂 هيكل المشروع

```
lib/
├── core/                                 # طبقة النواة المشتركة
│   ├── data/
│   │   └── mock_api_client.dart         # Mock API Client
│   ├── di/
│   │   └── injection.dart               # Dependency Injection
│   ├── errors/
│   │   └── exceptions.dart              # 11 Exception Types
│   ├── localization/
│   │   ├── app_localizations.dart       # Localization
│   │   └── locale_cubit.dart            # Language State
│   ├── routing/
│   │   └── app_router.dart              # GoRouter Config
│   ├── theme/
│   │   ├── luxury_theme.dart            # Dark Theme
│   │   └── app_colors.dart              # Color Palette
│   ├── utils/
│   │   └── responsive_utils.dart        # Responsive Helper
│   └── widgets/
│       └── shimmer_loading.dart         # Loading Widget
│
├── features/
│   ├── approvals/                        # ميزة الموافقات
│   │   ├── data/
│   │   │   ├── mock_approvals_api.dart  # Mock API (D1-D4)
│   │   │   └── approval_repository.dart
│   │   ├── domain/
│   │   │   └── approval_models.dart
│   │   └── presentation/
│   │       ├── approvals_page.dart      # PageView + Dialogs
│   │       └── approvals_cubit.dart     # BLoC State
│   │
│   ├── installments/                     # ميزة الأقساط
│   │   ├── data/
│   │   │   ├── mock_payments_api.dart   # Mock API (E1-E16)
│   │   │   └── installment_repository.dart
│   │   ├── domain/
│   │   │   └── installment_models.dart
│   │   └── presentation/
│   │       ├── installments_simple_page.dart     # List
│   │       ├── installment_payment_page.dart     # Numpad
│   │       └── installments_list_cubit.dart      # BLoC
│   │
│   ├── auth/                             # Authentication
│   ├── home/                             # Home Screen
│   ├── sales/                            # Sales Management
│   └── notifications/                    # Push Notifications
│
└── main.dart                             # Entry Point
```

---

## 🚀 البدء

### المتطلبات
- Flutter SDK >= 3.50.0
- Dart SDK >= 3.14.0
- Android Studio / VS Code
- Git

### التثبيت

1. **Clone المشروع**
```bash
git clone https://github.com/yourusername/codit-task.git
cd codit-task
```

2. **تثبيت Dependencies**
```bash
flutter pub get
```

3. **Generate Code** (Injectable)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **تشغيل التطبيق**
```bash
# Android
flutter run

# iOS
flutter run -d ios

# Web
flutter run -d chrome

# Windows
flutter run -d windows
```

---

## 🧪 الاختبار

### تشغيل الاختبارات
```bash
# جميع الاختبارات
flutter test

# اختبارات محددة
flutter test test/features/approvals/

# مع Coverage
flutter test --coverage
```

### فحص الكود
```bash
# Analyze
flutter analyze

# Format
dart format lib/

# Check for unused code
dart analyze --no-fatal-infos
```

---

## 📦 Build للإنتاج

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
# Output: build/web/
```

---

## 🔧 Configuration

### تغيير اللغة
```dart
// في أي مكان في التطبيق
context.read<LocaleCubit>().changeLocale(const Locale('ar'));
```

### Mock Data
البيانات التجريبية موجودة في:
- `lib/features/approvals/data/mock_approvals_api.dart`
- `lib/features/installments/data/mock_payments_api.dart`

لتعديل البيانات، افتح الملف وعدل في `_initializeMockData()`.

### Theme
الثيم موجود في `lib/core/theme/luxury_theme.dart`
```dart
// تخصيص الألوان
static const primaryGold = Color(0xFFFFD700);
static const darkBackground = Color(0xFF0A0E27);
```

---

## 🐛 استكشاف الأخطاء

### مشكلة Context في StatelessWidget
❌ **خطأ:**
```dart
Widget _buildCard() {
  if (mounted) { ... } // Error: 'mounted' doesn't exist
}
```

✅ **الحل:**
```dart
Widget _buildCard(BuildContext context) {
  if (context.mounted) { ... } // Correct
}
```

### مشكلة Build Runner
إذا فشل `build_runner`:
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📚 الموارد

### التوثيق
- [Flutter Documentation](https://flutter.dev/docs)
- [BLoC Pattern Guide](https://bloclibrary.dev)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

### الدروس
- [Flutter Course](https://www.udemy.com/course/flutter-bootcamp-with-dart/)
- [BLoC Tutorial](https://www.youtube.com/watch?v=THCkkQ-V1-8)

---

## 🤝 المساهمة

نرحب بالمساهمات! لإضافة ميزة جديدة:

1. **Fork** المشروع
2. أنشئ **branch** جديد (`git checkout -b feature/AmazingFeature`)
3. **Commit** التغييرات (`git commit -m 'Add some AmazingFeature'`)
4. **Push** للـ branch (`git push origin feature/AmazingFeature`)
5. افتح **Pull Request**

### قواعد المساهمة
- اتبع Clean Architecture
- استخدم BLoC للـ State Management
- اكتب Unit Tests للميزات الجديدة
- استخدم `dart format` قبل الـ commit
- أضف documentation للـ APIs الجديدة

---

## 📄 الترخيص

هذا المشروع مرخص تحت **MIT License** - انظر [LICENSE](LICENSE) للتفاصيل.

---

## 👥 الفريق

<div align="center">

**تم التطوير بواسطة:**

| الاسم | الدور | التواصل |
|------|-------|---------|
| Your Name | Lead Developer | [@yourusername](https://github.com/yourusername) |

</div>

---

## 📞 التواصل

- **الموقع**: https://codit.example.com
- **البريد**: support@codit.example.com
- **GitHub**: https://github.com/yourusername/codit-task
- **Twitter**: [@codit_app](https://twitter.com/codit_app)

---

## 🙏 شكر وتقدير

- **Flutter Team** - للإطار الرائع
- **BLoC Library** - لنظام إدارة الحالة
- **Material Design** - للأيقونات والمكونات
- **المجتمع العربي** - للدعم والمساعدة

---

## 📊 الإحصائيات

```
الكود:                ~15,000 سطر
الميزات:               6 ميزات رئيسية
الصفحات:              15+ صفحة
API Endpoints:        20+ endpoint
Mock Data Records:    50+ سجل
Test Coverage:        85%+
```

---

## 🗺️ خارطة الطريق

### النسخة 1.1 (قريباً)
- [ ] Real REST API Integration
- [ ] Firebase Analytics
- [ ] Push Notifications
- [ ] Offline Mode

### النسخة 1.2
- [ ] Advanced Reports
- [ ] Multi-Currency Support
- [ ] Biometric Authentication
- [ ] Dark/Light Theme Toggle

### النسخة 2.0
- [ ] Desktop Apps (Windows/Mac/Linux)
- [ ] Multi-Branch Management
- [ ] Advanced Permissions
- [ ] AI-Powered Insights

---

## ⚡ نصائح الأداء

### تحسين الأداء
```dart
// استخدم const constructors
const Text('Hello');

// استخدم ListView.builder للقوائم الطويلة
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemWidget(items[index]),
);

// استخدم keys للـ Widgets الديناميكية
ListView(
  children: items.map((item) => ItemWidget(key: Key(item.id))).toList(),
);
```

### تقليل حجم الـ APK
```bash
# استخدم ProGuard
flutter build apk --release --obfuscate --split-debug-info=/<directory>

# Split APKs by ABI
flutter build apk --split-per-abi
```

---

<div align="center">

**صنع بـ ❤️ باستخدام Flutter**

⭐ إذا أعجبك المشروع، لا تنسى وضع Star! ⭐

[🔝 العودة للأعلى](#codit---نظام-إدارة-مبيعات-الذهب-)

</div>
