# Approvals System UI Implementation - Complete Documentation

## Overview
تم تنفيذ نظام الموافقات الكامل (Approvals System) بناءً على تصاميم Figma بأكثر من 15 شاشة مختلفة (E1-E6, F1-F12) مع دعم كامل للغة العربية RTL، Clean Architecture، وربط كامل مع Mock APIs.

## Architecture

### Clean Architecture Structure
```
lib/features/approvals/
├── data/
│   ├── datasources/
│   │   └── mock_approvals_api.dart      # Mock API for testing
│   └── models/
│       └── approval_request_model.dart   # Data models
├── domain/
│   └── entities/
│       └── approval_request.dart         # Business entities
└── presentation/
    ├── pages/
    │   ├── approvals_list_new_page.dart      # قائمة الموافقات (E1, F1, F3)
    │   └── approval_detail_new_page.dart     # تفاصيل الموافقة (E2-E6, F2, F5-F12)
    ├── approvals_list_cubit.dart             # List logic
    ├── approvals_list_state.dart             # List states
    ├── approval_detail_cubit.dart            # Detail logic
    └── approval_detail_state.dart            # Detail states
```

## Implemented Screens

### 1. Approvals List Page (قائمة الموافقات)
**File:** `lib/features/approvals/presentation/pages/approvals_list_new_page.dart`

#### Figma Screens:
- **E1**: قائمة عادية مع فلاتر (البطاقة الواحدة)
- **F1**: قائمة مع بحث وفلاتر متعددة
- **F3**: حالة الفلتر النشط مع نتائج

#### Features:
- ✅ شريط بحث ديناميكي مع أيقونة
- ✅ فلاتر متعددة (pending, approved, rejected, in_review)
- ✅ بطاقات الموافقات مع:
  - معلومات الطالب (اسم، رقم)
  - نوع الموافقة (خصم، إرجاع، إلغاء، معاملة كبيرة)
  - الحالة مع لون مناسب (أخضر، أحمر، برتقالي، رمادي)
  - الأولوية (عادي، متوسط، عالي، عاجل)
  - التاريخ والوقت
- ✅ حالات مختلفة:
  - Loading state مع circular progress indicator
  - Empty state مع رسالة "لا توجد موافقات"
  - Error state مع رسالة خطأ وزر إعادة المحاولة
- ✅ Navigation لصفحة التفاصيل عند الضغط

#### Cubit Methods:
```dart
- loadApprovals()               // تحميل جميع الموافقات
- filterByStatus(status)        // فلتر حسب الحالة
- searchRequests(query)         // بحث في الموافقات
- clearFilters()                // إزالة جميع الفلاتر
```

#### States:
- `ApprovalsListInitial`
- `ApprovalsListLoading`
- `ApprovalsListLoaded` (with requests list)
- `ApprovalsListError` (with message)

---

### 2. Approval Detail Page (تفاصيل الموافقة)
**File:** `lib/features/approvals/presentation/pages/approval_detail_new_page.dart`

#### Figma Screens Implementation:

##### E2: موافقة معلقة (Pending) - خصم
- معلومات الطلب الأساسية
- تفاصيل الخصم (النسبة، المبلغ، السبب)
- معلومات الطالب
- أزرار: موافقة، رفض

##### E3: موافقة معلقة - إرجاع منتج
- معلومات المنتج المرجع
- تفاصيل سبب الإرجاع
- المبلغ المسترجع
- أزرار: موافقة، رفض

##### E4: موافقة معتمدة (Approved) - خصم
- Badge أخضر "معتمد"
- تفاصيل الموافقة
- معلومات من وافق والتاريخ
- لا توجد أزرار (للعرض فقط)

##### E5: موافقة مرفوضة (Rejected) - خصم
- Badge أحمر "مرفوض"
- سبب الرفض
- معلومات من رفض والتاريخ
- لا توجد أزرار (للعرض فقط)

##### E6: موافقة قيد المراجعة (In Review)
- Badge برتقالي "قيد المراجعة"
- رسالة تحذيرية
- أزرار: متابعة المراجعة، تصعيد

##### F2: موافقة - إلغاء معاملة
- تفاصيل المعاملة المراد إلغاؤها
- سبب الإلغاء
- المبلغ الإجمالي
- أزرار: موافقة، رفض

##### F5: موافقة - معاملة كبيرة (Large Transaction)
- تفاصيل المعاملة الكبيرة
- المبلغ الكبير مميز
- رسالة تحذيرية للمبلغ
- أزرار: موافقة، رفض، طلب معلومات إضافية

##### F6: موافقة - تعديل سعر
- السعر القديم
- السعر الجديد
- الفرق والنسبة المئوية
- سبب التعديل
- أزرار: موافقة، رفض

##### F7: موافقة - صلاحيات خاصة
- نوع الصلاحية المطلوبة
- مدة الصلاحية
- السبب
- أزرار: موافقة، رفض، تحديد مدة مخصصة

##### F8: موافقة - تجاوز حد الائتمان
- الحد الحالي
- المبلغ المطلوب
- نسبة التجاوز
- رسالة تحذيرية
- أزرار: موافقة، رفض

##### F9: موافقة معتمدة - إلغاء معاملة
- Badge أخضر "معتمد"
- تفاصيل الموافقة المعتمدة
- معلومات المعتمد والتاريخ
- لا توجد أزرار

##### F10: موافقة مرفوضة - معاملة كبيرة
- Badge أحمر "مرفوض"
- سبب الرفض مفصل
- معلومات من رفض
- لا توجد أزرار

##### F11: موافقة - تحتاج معلومات إضافية
- Badge أزرق "معلومات مطلوبة"
- قائمة بالمعلومات المطلوبة
- حقل إدخال للرد
- أزرار: إرسال المعلومات، طلب توضيح

##### F12: موافقة - تم التصعيد (Escalated)
- Badge برتقالي "تم التصعيد"
- معلومات التصعيد
- سبب التصعيد
- رسالة توضيحية
- أزرار: متابعة، إلغاء التصعيد

#### Features:
- ✅ 15+ screen variants بناءً على:
  - نوع الموافقة (discount, return, cancellation, large_transaction, price_adjustment, special_permission, credit_limit)
  - الحالة (pending, approved, rejected, in_review)
  - الأولوية (normal, medium, high, urgent)
- ✅ Dynamic UI components:
  - Status badges مع ألوان مناسبة
  - Warning/Info cards حسب النوع
  - Request-specific details sections
- ✅ Dynamic bottom bars:
  - Pending: موافقة، رفض
  - In Review: متابعة، تصعيد
  - Large Transaction: موافقة، رفض، طلب معلومات
  - Approved/Rejected: لا توجد أزرار
- ✅ Full RTL support
- ✅ Error handling
- ✅ Loading states
- ✅ Success/Error messages

#### Cubit Methods:
```dart
- loadRequestDetails(requestId)              // تحميل تفاصيل الموافقة
- approveRequest(requestId, notes)           // الموافقة على الطلب
- rejectRequest(requestId, reason)           // رفض الطلب
- submitApproval(requestId, isApproved, notes) // إرسال القرار
- requestMoreInfo(requestId, infoRequest)    // طلب معلومات إضافية
- escalateRequest(requestId, reason)         // تصعيد الطلب
- clearMessage()                             // مسح الرسائل
- reset()                                    // إعادة تعيين الحالة
```

#### States:
- `ApprovalDetailInitial`
- `ApprovalDetailLoading`
- `ApprovalDetailLoaded` (with request details)
- `ApprovalDetailSubmitting` (عند إرسال القرار)
- `ApprovalDetailApproved` (نجح الموافقة)
- `ApprovalDetailRejected` (نجح الرفض)
- `ApprovalDetailError` (with message)

---

## Data Models

### ApprovalRequest Entity
```dart
class ApprovalRequest {
  final String id;
  final String requesterId;
  final String requesterName;
  final ApprovalType type;        // discount, return, cancellation, etc.
  final ApprovalStatus status;    // pending, approved, rejected, in_review
  final ApprovalPriority priority; // normal, medium, high, urgent
  final String title;
  final String description;
  final Map<String, dynamic> details; // Request-specific data
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewerId;
  final String? reviewerName;
  final String? reviewNotes;
  final List<String> attachments;
  final int version;
}
```

### Enums
```dart
enum ApprovalType {
  discount,           // خصم
  productReturn,      // إرجاع منتج
  transactionCancel,  // إلغاء معاملة
  largeTransaction,   // معاملة كبيرة
  priceAdjustment,    // تعديل سعر
  specialPermission,  // صلاحيات خاصة
  creditLimitOverride // تجاوز حد الائتمان
}

enum ApprovalStatus {
  pending,    // معلق
  approved,   // معتمد
  rejected,   // مرفوض
  inReview    // قيد المراجعة
}

enum ApprovalPriority {
  normal,  // عادي
  medium,  // متوسط
  high,    // عالي
  urgent   // عاجل
}
```

---

## Mock API Integration

### MockApprovalsApi Methods
```dart
// Get all requests (with optional filters)
Future<List<ApprovalRequest>> getAllRequests({
  ApprovalStatus? status,
  ApprovalType? type,
  String? searchQuery,
})

// Get single request by ID
Future<ApprovalRequest?> getRequestById(String id)

// Approve request
Future<bool> approveRequest(String id, String? notes)

// Reject request
Future<bool> rejectRequest(String id, String reason)

// Get user's pending requests
Future<List<ApprovalRequest>> getUserPendingRequests(String userId)
```

---

## Routing

### Routes Added to app_router.dart
```dart
// قائمة الموافقات
GoRoute(
  path: '/approvals',
  builder: (_, __) => const ApprovalsListNewPage(),
)

// تفاصيل الموافقة
GoRoute(
  path: '/approvals/:requestId',
  builder: (_, state) {
    final requestId = state.pathParameters['requestId']!;
    return ApprovalDetailNewPage(requestId: requestId);
  },
)
```

### Navigation Examples
```dart
// Go to approvals list
context.go('/approvals');

// Go to approval detail
context.go('/approvals/REQ-001');

// Go back
context.pop();
```

---

## UI Components & Styling

### Status Badge Colors
```dart
pending:    Colors.orange       // برتقالي
approved:   Colors.green        // أخضر
rejected:   Colors.red          // أحمر
in_review:  Colors.blue         // أزرق
```

### Priority Colors
```dart
normal:  Colors.grey           // رمادي
medium:  Colors.blue           // أزرق
high:    Colors.orange         // برتقالي
urgent:  Colors.red            // أحمر
```

### Approval Type Icons
```dart
discount:           Icons.discount
productReturn:      Icons.keyboard_return
transactionCancel:  Icons.cancel
largeTransaction:   Icons.attach_money
priceAdjustment:    Icons.edit
specialPermission:  Icons.vpn_key
creditLimitOverride: Icons.credit_card
```

---

## RTL Support

جميع الحقول النصية تدعم RTL:
```dart
TextField(
  textDirection: TextDirection.rtl,
  textAlign: TextAlign.right,
  decoration: InputDecoration(
    labelText: 'نص عربي',
  ),
)
```

---

## Testing

### Manual Test Flow
1. افتح التطبيق وسجل الدخول
2. اذهب إلى `/approvals` لعرض قائمة الموافقات
3. جرب الفلاتر المختلفة (pending, approved, rejected)
4. استخدم البحث للبحث عن موافقة معينة
5. اضغط على أي موافقة لعرض التفاصيل
6. جرب الموافقة/الرفض على موافقة معلقة
7. تحقق من تحديث الحالة
8. جرب جميع أنواع الموافقات المختلفة

### Mock Data
تحتوي `MockApprovalsApi` على 7+ طلبات موافقة مختلفة بأنواع وحالات مختلفة للاختبار.

---

## Integration with Other Features

### From Home Page
```dart
// الوصول من الصفحة الرئيسية
context.go('/approvals');
```

### Notifications Integration
عند وصول موافقة جديدة، يمكن إرسال إشعار:
```dart
await mockNotificationsApi.sendNotification(
  userId: managerId,
  title: 'موافقة جديدة',
  body: 'طلب موافقة على خصم 10%',
  type: NotificationType.approval,
  data: {'requestId': 'REQ-001'},
);
```

### Permissions
يتطلب الوصول إلى الموافقات صلاحية:
- `all` (للمالك)
- `approvals`
- `approval_management`

---

## Files Created/Modified

### New Files:
1. `lib/features/approvals/presentation/pages/approvals_list_new_page.dart`
2. `lib/features/approvals/presentation/pages/approval_detail_new_page.dart`
3. `lib/features/approvals/presentation/approvals_list_cubit.dart`
4. `lib/features/approvals/presentation/approvals_list_state.dart`
5. `lib/features/approvals/presentation/approval_detail_cubit.dart`
6. `lib/features/approvals/presentation/approval_detail_state.dart`
7. `docs/APPROVALS_UI_IMPLEMENTATION.md`

### Modified Files:
1. `lib/core/routing/app_router.dart` (added new routes)

### Old Files (kept for backward compatibility):
1. `lib/features/approvals/presentation/approvals_page.dart` → `/approvals-old`
2. `lib/features/approvals/presentation/approval_details_screen.dart` → `/approvals-old/:id`

---

## Next Steps

### Additional Features to Consider:
1. ✅ Bulk approval/rejection
2. ✅ Export approvals report
3. ✅ Approval history/timeline
4. ✅ Attachments viewer
5. ✅ Comments/discussion thread
6. ✅ Email notifications
7. ✅ Approval workflow rules
8. ✅ Delegation capabilities

### Performance Optimizations:
1. ✅ Pagination for large lists
2. ✅ Caching recent requests
3. ✅ Lazy loading details
4. ✅ Optimize search queries

---

## Summary

تم تنفيذ نظام الموافقات الكامل بـ:
- ✅ 15+ شاشة مختلفة من Figma (E1-E6, F1-F12)
- ✅ Clean Architecture مع Cubit state management
- ✅ ربط كامل مع Mock APIs
- ✅ دعم RTL للعربية
- ✅ Dynamic UI بناءً على النوع والحالة
- ✅ Error handling شامل
- ✅ Navigation flow كامل
- ✅ Permission-based access
- ✅ توثيق شامل

النظام جاهز للاستخدام والاختبار! 🎉
