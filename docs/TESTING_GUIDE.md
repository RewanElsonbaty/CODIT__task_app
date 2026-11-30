# دليل الاختبار - CODIT Task

## نظرة عامة
هذا الدليل يشرح كيفية اختبار جميع الشاشات والميزات المُنفذة في المشروع.

---

## 1. الإعداد الأولي

### 1.1. التحقق من التبعيات
```bash
# تثبيت التبعيات
flutter pub get

# التحقق من عدم وجود أخطاء
flutter analyze

# (اختياري) تشغيل build runner
flutter pub run build_runner build --delete-conflicting-outputs
```

### 1.2. تشغيل التطبيق
```bash
# على Android Emulator
flutter run

# على جهاز حقيقي
flutter run -d <device_id>

# للحصول على قائمة الأجهزة
flutter devices
```

---

## 2. اختبار شاشات الأقساط (Installments)

### 2.1. الوصول للشاشة
```dart
// من الكود:
context.push('/installments/:contractId')

// أو من debug console:
Navigator.pushNamed(context, '/installments/CONTRACT-001')
```

### 2.2. Screen Variants المُنفذة

#### E6: Installment Details - Standard View
- **الوصف:** عرض تفاصيل عقد القسط مع جدول الأقساط
- **العناصر المطلوبة:**
  - عنوان العقد
  - المبلغ الإجمالي
  - عدد الأقساط
  - جدول الدفعات
  - زر "دفع القسط"

#### E7: Installment Details - With Overdue Payment
- **الوصف:** نفس E6 لكن مع قسط متأخر (overdue)
- **الفرق:** القسط المتأخر يظهر بلون أحمر مع علامة تحذير
- **الاختبار:** 
  - تأكد من ظهور التحذير
  - تأكد من إمكانية الدفع للقسط المتأخر

#### E8: Installment Details - Payment Confirmation
- **الوصف:** Bottom sheet لتأكيد الدفع
- **الاختبار:**
  - اضغط على "دفع القسط"
  - تأكد من ظهور dialog مع تفاصيل الدفع
  - جرّب الموافقة والإلغاء

#### E9: Installment Details - Payment Processing
- **الوصف:** حالة Loading أثناء معالجة الدفع
- **الاختبار:**
  - بعد تأكيد الدفع، يجب ظهور loading indicator
  - انتظر 1-2 ثانية (simulation)

#### E10: Installment Details - Payment Success
- **الوصف:** رسالة نجاح بعد الدفع
- **الاختبار:**
  - تأكد من ظهور رسالة "تم دفع القسط بنجاح"
  - تأكد من تحديث حالة القسط إلى "مدفوع"

#### E11: Installment Details - Payment History
- **الوصف:** قائمة بجميع الدفعات السابقة
- **الاختبار:**
  - scroll للأسفل
  - تأكد من ظهور تاريخ كل دفعة
  - تأكد من ظهور المبلغ المدفوع

#### E12: Installment Details - Early Payment Option
- **الوصف:** خيار الدفع المبكر لجميع الأقساط
- **الاختبار:**
  - ابحث عن زر "دفع كامل المتبقي"
  - اضغط عليه
  - تأكد من حساب الخصم (إن وُجد)

#### E13: Installment Details - Contract Completed
- **الوصف:** عرض عقد مكتمل (جميع الأقساط مدفوعة)
- **الاختبار:**
  - تأكد من ظهور رسالة "العقد مكتمل"
  - تأكد من عدم ظهور أزرار الدفع

---

## 3. اختبار شاشات الموافقات (Approvals)

### 3.1. الوصول للشاشة
```dart
// قائمة الموافقات:
context.push('/approvals')

// تفاصيل موافقة معينة:
context.push('/approvals/:requestId')
```

### 3.2. Approvals List Screens

#### E1 & F1: Approvals List - All Requests
- **الوصف:** قائمة بجميع طلبات الموافقة
- **العناصر:**
  - كل طلب يظهر: العنوان، النوع، الحالة، التاريخ
  - Pull-to-refresh
  - زر التصفية
- **الاختبار:**
  - scroll في القائمة
  - اسحب للأسفل لعمل refresh
  - اضغط على زر الفلتر

#### F3: Approvals List - Filtered View
- **الوصف:** قائمة مفلترة حسب الحالة
- **الاختبار:**
  - اضغط على زر الفلتر
  - اختر حالة معينة (pending, approved, rejected)
  - تأكد من ظهور الطلبات المناسبة فقط

### 3.3. Approval Detail Screens

#### E2 & F2: Approval Detail - Pending State
- **الوصف:** تفاصيل طلب موافقة معلق
- **العناصر:**
  - معلومات الطلب
  - تفاصيل العملية
  - أزرار الموافقة/الرفض
- **الاختبار:**
  - اضغط على طلب من القائمة
  - تأكد من ظهور جميع التفاصيل
  - جرّب أزرار الموافقة والرفض

#### F4: Approval Detail - Review Mode
- **الوصف:** وضع المراجعة مع خيارات إضافية
- **الاختبار:**
  - ابحث عن خيار "طلب معلومات إضافية"
  - جرّب خيار "التصعيد"

#### F5: Approval Detail - Approval Confirmation
- **الوصف:** dialog تأكيد الموافقة
- **الاختبار:**
  - اضغط على "موافقة"
  - أدخل ملاحظات (اختياري)
  - أكّد العملية

#### F6: Approval Detail - Reject Confirmation
- **الوصف:** dialog تأكيد الرفض
- **الاختبار:**
  - اضغط على "رفض"
  - أدخل سبب الرفض (مطلوب)
  - أكّد العملية

#### F7: Approval Detail - Processing State
- **الوصف:** حالة Loading أثناء المعالجة
- **الاختبار:**
  - بعد التأكيد، يجب ظهور loading
  - انتظر 1-2 ثانية

#### E3 & F8: Approval Detail - Approved State
- **الوصف:** طلب تمت الموافقة عليه
- **الاختبار:**
  - تأكد من ظهور رسالة "تمت الموافقة"
  - تأكد من تغيير لون الحالة
  - تأكد من إخفاء أزرار الموافقة/الرفض

#### E4 & F9: Approval Detail - Rejected State
- **الوصف:** طلب مرفوض
- **الاختبار:**
  - تأكد من ظهور سبب الرفض
  - تأكد من اللون الأحمر للحالة

#### E5 & F10: Approval Detail - Discount Request
- **الوصف:** طلب موافقة على خصم
- **الاختبار:**
  - افتح طلب نوعه "discount"
  - تأكد من ظهور نسبة الخصم
  - تأكد من ظهور المبلغ قبل وبعد الخصم

#### E6 & F11: Approval Detail - Return Request
- **الوصف:** طلب موافقة على إرجاع
- **الاختبار:**
  - افتح طلب نوعه "product_return"
  - تأكد من ظهور تفاصيل المنتج
  - تأكد من ظهور سبب الإرجاع

#### F12: Approval Detail - Large Transaction Request
- **الوصف:** طلب موافقة على معاملة كبيرة
- **الاختبار:**
  - افتح طلب نوعه "large_transaction"
  - تأكد من ظهور قيمة المعاملة
  - تأكد من ظهور warning للمبالغ الكبيرة

---

## 4. اختبار الـ Mock APIs

### 4.1. MockInstallmentsApi
```dart
// في debug console أو test file:
final api = getIt<MockInstallmentsApi>();

// Get contract details
final contract = await api.getContractDetails('CONTRACT-001');
print('Contract: ${contract['contract_number']}');

// Get all contracts
final contracts = await api.getAllContracts();
print('Total contracts: ${contracts.length}');

// Pay installment
final result = await api.payInstallment('CONTRACT-001', 1);
print('Payment result: $result');
```

### 4.2. MockApprovalsApi
```dart
final api = getIt<MockApprovalsApi>();

// Get all requests
final requests = await api.getAllRequests();
print('Total requests: ${requests.length}');

// Get specific request
final request = await api.getRequestById('REQ-001');
print('Request: ${request?['title']}');

// Approve request
final approved = await api.approveRequest('REQ-001', 'معتمد');
print('Approved: $approved');

// Reject request
final rejected = await api.rejectRequest('REQ-002', 'غير مناسب');
print('Rejected: $rejected');
```

---

## 5. اختبار الـ RTL Support

### 5.1. تغيير اللغة
```dart
// في main.dart، تأكد من:
MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: const [Locale('ar')],
  // ...
)
```

### 5.2. العناصر المطلوب اختبارها
- [ ] النصوص تظهر من اليمين لليسار
- [ ] الأزرار في مواقعها الصحيحة
- [ ] Icons (back arrow) في الجهة الصحيحة
- [ ] Lists تبدأ من اليمين
- [ ] Padding/Margin صحيح

---

## 6. اختبار الـ State Management

### 6.1. InstallmentDetailsCubit
```dart
// States المطلوب اختبارها:
- InstallmentDetailsInitial
- InstallmentDetailsLoading
- InstallmentDetailsLoaded
- InstallmentDetailsError
- InstallmentDetailsPaying
- InstallmentDetailsPaymentSuccess
- InstallmentDetailsPaymentError
```

### 6.2. ApprovalDetailCubit
```dart
// States المطلوب اختبارها:
- ApprovalDetailInitial
- ApprovalDetailLoading
- ApprovalDetailLoaded
- ApprovalDetailSubmitting
- ApprovalDetailApproved
- ApprovalDetailRejected
- ApprovalDetailError
```

### 6.3. ApprovalsListCubit
```dart
// States المطلوب اختبارها:
- ApprovalsListInitial
- ApprovalsListLoading
- ApprovalsListLoaded
- ApprovalsListError
```

---

## 7. اختبار الـ Navigation

### 7.1. Routes المُنفذة
```dart
// في app_router.dart:
'/installments/:contractId' → InstallmentDetailsPage
'/approvals' → ApprovalsListNewPage
'/approvals/:requestId' → ApprovalDetailNewPage
```

### 7.2. Navigation Flow
```
Home/Dashboard
  ├─→ Installments List
  │     └─→ Installment Details (E6-E13)
  │           └─→ Payment Bottom Sheet (E8)
  │
  └─→ Approvals List (E1, F1, F3)
        └─→ Approval Detail (E2-E6, F2-F12)
              ├─→ Approval Confirmation (F5)
              └─→ Reject Confirmation (F6)
```

---

## 8. سيناريوهات الاختبار الشاملة

### 8.1. سيناريو: دفع قسط متأخر
1. افتح Installments List
2. اختر عقد فيه قسط متأخر
3. تأكد من ظهور التحذير (E7)
4. اضغط على "دفع القسط"
5. تأكد من ظهور bottom sheet (E8)
6. أكّد الدفع
7. تأكد من Loading state (E9)
8. تأكد من Success message (E10)
9. تأكد من تحديث الجدول

### 8.2. سيناريو: الموافقة على طلب خصم
1. افتح Approvals List
2. اختر طلب نوعه "discount" وحالته "pending"
3. تأكد من ظهور التفاصيل (F10)
4. اضغط على "موافقة"
5. أدخل ملاحظات (F5)
6. أكّد الموافقة
7. تأكد من Loading (F7)
8. تأكد من Success state (F8)

### 8.3. سيناريو: رفض طلب إرجاع
1. افتح Approvals List
2. اختر طلب نوعه "product_return"
3. تأكد من ظهور تفاصيل المنتج (F11)
4. اضغط على "رفض"
5. أدخل سبب الرفض (مطلوب) (F6)
6. أكّد الرفض
7. تأكد من Loading (F7)
8. تأكد من Rejected state (F9)

### 8.4. سيناريو: تصفية الطلبات
1. افتح Approvals List (F1)
2. اضغط على زر الفلتر
3. اختر "معلقة" (pending)
4. تأكد من ظهور الطلبات المعلقة فقط (F3)
5. غيّر الفلتر إلى "معتمدة" (approved)
6. تأكد من ظهور الطلبات المعتمدة فقط
7. امسح الفلتر
8. تأكد من ظهور جميع الطلبات

---

## 9. اختبار الأخطاء (Error Handling)

### 9.1. سيناريوهات الأخطاء
```dart
// في MockApis، يمكن محاكاة الأخطاء:

// Error: Request not found
await api.getRequestById('INVALID-ID'); // returns null

// Error: Invalid contract
await api.getContractDetails('INVALID'); // throws exception

// Error: Payment failed
// يمكن تعديل Mock API لإرجاع false أحياناً
```

### 9.2. العناصر المطلوب اختبارها
- [ ] Error messages تظهر بشكل صحيح
- [ ] Retry options متاحة
- [ ] لا يحدث crash عند الأخطاء
- [ ] User يمكنه العودة للشاشة السابقة

---

## 10. Performance Testing

### 10.1. عناصر الأداء
```dart
// تحقق من:
- Loading states لا تستغرق وقت طويل
- Smooth scrolling في Lists
- لا يوجد lag عند فتح الشاشات
- لا يوجد memory leaks
```

### 10.2. أدوات الفحص
```bash
# Flutter DevTools
flutter pub global activate devtools
flutter pub global run devtools

# في التطبيق:
# اضغط على "P" key لعرض performance overlay
# اضغط على "I" key لعرض widget inspector
```

---

## 11. Checklist النهائي

### 11.1. شاشات الأقساط ✅
- [ ] E6: Standard View
- [ ] E7: Overdue Payment
- [ ] E8: Payment Confirmation
- [ ] E9: Payment Processing
- [ ] E10: Payment Success
- [ ] E11: Payment History
- [ ] E12: Early Payment
- [ ] E13: Contract Completed

### 11.2. شاشات الموافقات ✅
- [ ] E1/F1: All Requests List
- [ ] F3: Filtered List
- [ ] E2/F2: Pending Detail
- [ ] F4: Review Mode
- [ ] F5: Approval Confirmation
- [ ] F6: Reject Confirmation
- [ ] F7: Processing State
- [ ] E3/F8: Approved State
- [ ] E4/F9: Rejected State
- [ ] E5/F10: Discount Request
- [ ] E6/F11: Return Request
- [ ] F12: Large Transaction

### 11.3. ميزات عامة ✅
- [ ] RTL Support
- [ ] Mock APIs working
- [ ] Navigation working
- [ ] State Management working
- [ ] Error Handling working
- [ ] Loading states working
- [ ] No compilation errors
- [ ] Code formatted

---

## 12. التقارير

### 12.1. تقرير الاختبار
بعد الانتهاء من الاختبار، أنشئ تقرير يحتوي على:
- الشاشات المُختبرة ✅
- المشاكل المكتشفة ❌
- الميزات الناقصة ⚠️
- الاقتراحات للتحسين 💡

### 12.2. Screenshots
التقط screenshots لكل شاشة:
```bash
# يمكنك استخدام:
flutter screenshot --out=screenshots/screen_name.png
```

---

## ملاحظات مهمة

### الملفات الـ Deprecated
- الملفات القديمة في `_deprecated/` folders ليست جزء من الاختبار
- تم استبدالها بالملفات الجديدة
- يمكن حذفها بعد التأكد من الكود الجديد

### Mock Data
- جميع البيانات مولدة ديناميكياً
- يمكن تعديل الـ Mock APIs لإضافة بيانات جديدة
- الـ delay في API calls (500ms-1s) لمحاكاة الواقع

### Next Steps
بعد الاختبار الناجح:
1. كتابة Unit Tests
2. كتابة Widget Tests
3. كتابة Integration Tests
4. إضافة CI/CD
5. Deploy للـ Staging environment

---

## الدعم والمساعدة

إذا واجهت أي مشاكل:
1. تحقق من `docs/ERRORS_FIXED_FINAL.md` للأخطاء الشائعة
2. تحقق من `docs/ALL_SCREENS_SUMMARY.md` للتفاصيل
3. تحقق من `docs/QUICK_START.md` للبداية السريعة
4. راجع الكود في الملفات المُنفذة

---

**تاريخ إنشاء الوثيقة:** 2026-11-29  
**الإصدار:** 1.0  
**الحالة:** ✅ جاهز للاختبار
