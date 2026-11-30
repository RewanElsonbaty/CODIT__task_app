# دليل البدء السريع | Quick Start Guide

## نظرة سريعة | Quick Overview

تم تنفيذ **33+ شاشة** من تصاميم Figma بالكامل! 🎉

---

## الملفات الرئيسية | Main Files

### 1. نظام الأقساط | Installments (8 شاشات)
📁 `lib/features/installments/presentation/pages/installment_details_page.dart`

**Route:**
```dart
context.go('/installments/CONTRACT-001');
```

**الشاشات:**
- E6: تفاصيل عقد نشط
- E7: قسط متأخر
- E8: قسط في خطر
- E9: قسط مكتمل
- E10: دفعة معلقة
- E11: موافقة على قسط
- E12: رفض طلب قسط
- E13: تسجيل دفعة

---

### 2. نظام الموافقات | Approvals (15+ شاشة)
📁 `lib/features/approvals/presentation/pages/approvals_list_new_page.dart`  
📁 `lib/features/approvals/presentation/pages/approval_detail_new_page.dart`

**Routes:**
```dart
// قائمة الموافقات
context.go('/approvals');

// تفاصيل موافقة
context.go('/approvals/REQ-001');
```

**قائمة الموافقات:**
- E1: قائمة عادية
- F1: قائمة مع بحث وفلاتر
- F3: حالة فلتر نشط

**تفاصيل الموافقات:**
- E2: خصم (معلق)
- E3: إرجاع منتج (معلق)
- E4: خصم (معتمد)
- E5: خصم (مرفوض)
- E6: قيد المراجعة
- F2: إلغاء معاملة
- F5: معاملة كبيرة
- F6: تعديل سعر
- F7: صلاحيات خاصة
- F8: تجاوز حد الائتمان
- F9: إلغاء (معتمد)
- F10: معاملة كبيرة (مرفوض)
- F11: معلومات مطلوبة
- F12: تم التصعيد

---

## كيفية الاختبار | How to Test

### 1. تشغيل التطبيق
```bash
flutter run
```

### 2. تسجيل الدخول
- استخدم أي رقم هاتف
- أدخل OTP: `1234`
- سيتم التحقق تلقائياً

### 3. اختبار نظام الأقساط
```dart
// من الصفحة الرئيسية
context.go('/installments');

// اختر أي عقد
// أو استخدم مباشرة:
context.go('/installments/CONTRACT-001');
```

**جرب:**
- ✅ عرض تفاصيل العقد
- ✅ عرض جدول الأقساط
- ✅ تسجيل دفعة جديدة (زر "تسجيل دفعة")
- ✅ اختيار طريقة الدفع
- ✅ تأكيد الدفعة

### 4. اختبار نظام الموافقات
```dart
// اذهب إلى الموافقات
context.go('/approvals');
```

**جرب:**
- ✅ عرض قائمة الموافقات
- ✅ استخدام البحث
- ✅ تطبيق الفلاتر (pending, approved, rejected)
- ✅ الضغط على أي موافقة لعرض التفاصيل
- ✅ الموافقة على طلب معلق
- ✅ رفض طلب معلق
- ✅ عرض موافقة معتمدة
- ✅ عرض موافقة مرفوضة

---

## Mock Data

### عقود الأقساط المتوفرة:
```dart
CONTRACT-001  // نشط
CONTRACT-002  // متأخر
CONTRACT-003  // في خطر
CONTRACT-004  // مكتمل
CONTRACT-005  // دفعة معلقة
```

### طلبات الموافقات المتوفرة:
```dart
REQ-001  // خصم - معلق
REQ-002  // إرجاع منتج - معلق
REQ-003  // خصم - معتمد
REQ-004  // خصم - مرفوض
REQ-005  // قيد المراجعة
REQ-006  // إلغاء معاملة - معلق
REQ-007  // معاملة كبيرة - معلق
```

---

## الميزات الرئيسية | Key Features

### ✅ Clean Architecture
- Data Layer (Mock APIs)
- Domain Layer (Entities)
- Presentation Layer (Cubits, States, Pages)

### ✅ Cubit State Management
```dart
// مثال: InstallmentDetailsCubit
- loadContractDetails()
- recordPayment()
- approveRequest()
- rejectRequest()

// مثال: ApprovalDetailCubit
- loadRequestDetails()
- approveRequest()
- rejectRequest()
- submitApproval()
- requestMoreInfo()
- escalateRequest()
```

### ✅ Mock API Integration
```dart
// MockPaymentsApi
- getContractById()
- collectInstallment()

// MockApprovalsApi
- getAllRequests()
- getRequestById()
- approveRequest()
- rejectRequest()
```

### ✅ RTL Arabic Support
جميع حقول الإدخال تدعم العربية من اليمين لليسار:
```dart
TextField(
  textDirection: TextDirection.rtl,
  textAlign: TextAlign.right,
)
```

### ✅ Dynamic UI
- Status badges (نشط، متأخر، مكتمل، معلق، معتمد، مرفوض)
- Warning/Info cards
- Progress bars
- Dynamic bottom bars based on state

### ✅ Error Handling
- Loading states
- Error states with retry
- Success/Error messages
- Form validation

---

## البنية | Structure

```
lib/features/
├── installments/
│   ├── data/
│   │   └── datasources/
│   │       └── mock_payments_api.dart
│   ├── domain/
│   │   └── entities/
│   └── presentation/
│       ├── pages/
│       │   └── installment_details_page.dart
│       ├── widgets/
│       │   └── payment_bottom_sheet.dart
│       ├── installment_details_cubit.dart
│       └── installment_details_state.dart
│
└── approvals/
    ├── data/
    │   └── datasources/
    │       └── mock_approvals_api.dart
    ├── domain/
    │   └── entities/
    │       └── approval_request.dart
    └── presentation/
        ├── pages/
        │   ├── approvals_list_new_page.dart
        │   └── approval_detail_new_page.dart
        ├── approvals_list_cubit.dart
        ├── approvals_list_state.dart
        ├── approval_detail_cubit.dart
        └── approval_detail_state.dart
```

---

## التوثيق الكامل | Full Documentation

### 📄 ملفات التوثيق المتوفرة:

1. **نظام الأقساط**  
   `docs/INSTALLMENT_DETAILS_SCREENS.md`
   - شرح مفصل لكل شاشة
   - الميزات والمكونات
   - أمثلة الكود

2. **نظام الموافقات**  
   `docs/APPROVALS_UI_IMPLEMENTATION.md`
   - شرح مفصل لكل شاشة
   - أنواع الموافقات والحالات
   - أمثلة الكود

3. **ملخص جميع الشاشات**  
   `docs/ALL_SCREENS_SUMMARY.md`
   - نظرة شاملة على جميع الأنظمة
   - إحصائيات التنفيذ
   - التكامل بين الأنظمة

---

## الصلاحيات | Permissions

### للوصول إلى نظام الأقساط:
- `all` (المالك)
- `installments`
- `payments`

### للوصول إلى نظام الموافقات:
- `all` (المالك)
- `approvals`
- `approval_management`

---

## الأخطاء الشائعة | Common Issues

### 1. لا يمكن الوصول للصفحة
**الحل:** تأكد من تسجيل الدخول والصلاحيات الصحيحة

### 2. البيانات لا تظهر
**الحل:** تأكد من استخدام Contract ID أو Request ID صحيح من Mock Data

### 3. الأزرار لا تعمل
**الحل:** تحقق من الحالة (State) - بعض الحالات لا تسمح بالإجراءات

---

## الخطوات القادمة | Next Steps

### للتطوير:
1. ⬜ توصيل APIs حقيقية بدلاً من Mock
2. ⬜ إضافة Unit Tests
3. ⬜ إضافة Integration Tests
4. ⬜ تحسين الأداء
5. ⬜ إضافة Offline Support

### للتصميم:
1. ⬜ تحسين Animations
2. ⬜ إضافة Skeleton Loaders
3. ⬜ تحسين Error States
4. ⬜ إضافة Empty States أفضل

---

## الدعم | Support

للمزيد من المعلومات، راجع:
- 📄 `docs/INSTALLMENT_DETAILS_SCREENS.md`
- 📄 `docs/APPROVALS_UI_IMPLEMENTATION.md`
- 📄 `docs/ALL_SCREENS_SUMMARY.md`

---

## الخلاصة | Summary

✅ **33+ شاشة** تم تنفيذها بالكامل  
✅ **Clean Architecture** للكود المنظم  
✅ **Mock APIs** جاهزة للاختبار  
✅ **RTL Support** للعربية  
✅ **Full Documentation** موثق بالكامل

**جاهز للاستخدام والاختبار! 🚀**
