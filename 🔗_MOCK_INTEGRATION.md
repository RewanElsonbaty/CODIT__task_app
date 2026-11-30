# 🔗 Mock API Integration - تكامل Mock APIs

<div align="center">

# ✅ جميع الميزات متصلة بـ Mock APIs

**Clean Architecture | BLoC State | Exception Handling**

</div>

---

## 📊 نظرة عامة

### Mock APIs المتوفرة

| API | Data Records | Status | Methods |
|-----|--------------|--------|---------|
| `MockPaymentsApi` | E1-E16 (10 contracts) | ✅ | 6 methods |
| `MockApprovalsApi` | D1-D4 (4 approvals) | ✅ | 7 methods |
| `MockInstallmentRequestsApi` | Multiple | ✅ | 10 methods |
| `MockGoldSalesApi` | Multiple | ✅ | 8 methods |
| `MockBranchesApi` | Multiple | ✅ | 5 methods |

---

## 💳 MockPaymentsApi - Installments

### 📂 Location
```
lib/features/installments/data/mock_payments_api.dart
```

### 📋 Data Records (E1-E16)

```dart
{
  'id': 'E1',
  'customer_name': 'تحصيل من رصيد',
  'customer_phone': '01234567890',
  'total_amount': 1500.00,
  'paid_amount': 0.0,
  'remaining_amount': 1500.00,
  'installment_count': 3,
  'installment_amount': 500.00,
  'paid_installments': 0,
  'next_payment_date': '2024-12-05T...',
  'status': 'active',
  'payments': []
}

// E2, E3, E10, E11, E12, E13, E14, E15, E16
// Total: 10 contracts
```

### 🔧 Methods

#### 1. getAllContracts()
```dart
Future<List<Map<String, dynamic>>> getAllContracts() async {
  await _client.get('/payments/contracts');
  return List<Map<String, dynamic>>.from(_contracts);
}
```

**Usage:**
```dart
// In InstallmentsListCubit
final MockPaymentsApi _api = MockPaymentsApi();

Future<void> loadInstallments() async {
  try {
    emit(InstallmentsListLoading());
    final contracts = await _api.getAllContracts();
    emit(InstallmentsListLoaded(contracts));
  } catch (e) {
    emit(InstallmentsListError(message: e.toString()));
  }
}
```

#### 2. getContract(contractId)
```dart
Future<Map<String, dynamic>> getContract(String contractId) async {
  await _client.get('/payments/contracts/$contractId');
  
  final contract = _contracts.firstWhere(
    (c) => c['id'] == contractId,
    orElse: () => throw NotFoundException('العقد غير موجود'),
  );
  
  return Map<String, dynamic>.from(contract);
}
```

**Usage:**
```dart
// In InstallmentPaymentPage
Future<void> _loadContract() async {
  try {
    final contract = await _api.getContract(widget.contractId);
    setState(() {
      _contract = contract;
      _isLoading = false;
    });
  } catch (e) {
    // Handle error
  }
}
```

#### 3. recordPayment({...})
```dart
Future<Map<String, dynamic>> recordPayment({
  required String contractId,
  required double amount,
  required String type, // 'installment', 'partial', 'full'
  String? notes,
}) async {
  // Validate amount
  if (amount <= 0) {
    throw ValidationException('المبلغ يجب أن يكون أكبر من صفر');
  }
  
  // Update contract
  contract['paid_amount'] += amount;
  contract['remaining_amount'] -= amount;
  
  // Add payment record
  final payment = {
    'id': 'PAY_${random}',
    'amount': amount,
    'date': DateTime.now().toIso8601String(),
    'type': type,
  };
  
  contract['payments'].add(payment);
  
  // Update status if complete
  if (contract['remaining_amount'] <= 0) {
    contract['status'] = 'completed';
  }
  
  return {'success': true, 'payment': payment};
}
```

**Usage:**
```dart
// In InstallmentPaymentPage
Future<void> _recordPayment(String type) async {
  final amount = double.tryParse(_displayAmount) ?? 0;
  
  try {
    await _api.recordPayment(
      contractId: widget.contractId,
      amount: amount,
      type: type,
    );
    
    setState(() => _paymentSuccess = true);
    ExceptionHandler.showSuccessSnackBar(context, 'تم تسجيل الدفعة بنجاح');
    
    await _loadContract(); // Refresh
  } catch (e) {
    ExceptionHandler.showErrorSnackBar(context, 'فشل تسجيل الدفعة: $e');
  }
}
```

#### 4. payFullAmount({...})
```dart
Future<Map<String, dynamic>> payFullAmount({
  required String contractId,
  String? notes,
}) async {
  final contract = await getContract(contractId);
  final remainingAmount = contract['remaining_amount'] as double;
  
  return await recordPayment(
    contractId: contractId,
    amount: remainingAmount,
    type: 'full',
    notes: notes,
  );
}
```

**Usage:**
```dart
// In InstallmentPaymentPage
Future<void> _payFullAmount() async {
  final confirmed = await _showConfirmDialog(
    'تسديد المبلغ كاملاً',
    'هل أنت متأكد من تسديد المبلغ المتبقي كاملاً؟',
  );
  
  if (confirmed == true) {
    try {
      await _api.payFullAmount(contractId: widget.contractId);
      ExceptionHandler.showSuccessSnackBar(context, 'تم تسديد المبلغ كاملاً');
    } catch (e) {
      ExceptionHandler.showErrorSnackBar(context, 'فشل التسديد: $e');
    }
  }
}
```

#### 5. createInstallmentContract({...})
```dart
Future<Map<String, dynamic>> createInstallmentContract({
  required String customerName,
  required String customerPhone,
  required double totalAmount,
  required int installmentCount,
  String? notes,
}) async {
  // Validate
  if (totalAmount <= 0) {
    throw ValidationException('المبلغ الإجمالي يجب أن يكون أكبر من صفر');
  }
  
  // Create new contract
  final contract = {
    'id': 'E${random}',
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'total_amount': totalAmount,
    'paid_amount': 0.0,
    'remaining_amount': totalAmount,
    'installment_count': installmentCount,
    'installment_amount': totalAmount / installmentCount,
    'paid_installments': 0,
    'status': 'active',
    'payments': [],
  };
  
  _contracts.add(contract);
  
  return {'success': true, 'contract': contract};
}
```

#### 6. cancelContract(contractId)
```dart
Future<void> cancelContract(String contractId) async {
  final contract = await getContract(contractId);
  contract['status'] = 'cancelled';
}
```

---

## 🔖 MockApprovalsApi - Approvals

### 📂 Location
```
lib/features/approvals/data/mock_approvals_api.dart
```

### 📋 Data Records (D1-D4)

```dart
{
  'id': 'D1',
  'type': 'discount',
  'title': 'خصم ميكانيكال تعديل',
  'description': 'طلب خصم على معاملة بيع',
  'metadata': {
    'product_id': 'prod_001',
    'original_price': 1255.00,
    'discount_percentage': 10.0,
    'warning_message': 'خدارة ميكانيكال تعديل: الكرتون أوراق...',
  },
  'requester_name': 'أحمد محمود',
  'requester_branch': 'فرع منيا سره',
  'status': 'pending',
  'priority': 'high',
  'approvers': [
    {
      'name': 'محمد محسن',
      'branch': 'فرع الكرم',
      'amount': 1998.00,
    }
  ]
}

// D2, D3, D4
// Total: 4 approval requests
```

### 🔧 Methods

#### 1. getRequests({status})
```dart
Future<List<Map<String, dynamic>>> getRequests({String? status}) async {
  await _client.get('/approvals/requests', 
    queryParameters: status != null ? {'status': status} : null);
  
  if (status != null) {
    return _requests.where((r) => r['status'] == status).toList();
  }
  
  return List<Map<String, dynamic>>.from(_requests);
}
```

**Usage:**
```dart
// In ApprovalsPage
final api = MockApprovalsApi();
final pendingRequests = await api.getRequests(status: 'pending');

// Display in PageView
PageView.builder(
  controller: PageController(viewportFraction: 0.85),
  itemCount: pendingRequests.length,
  itemBuilder: (context, index) {
    final approval = pendingRequests[index];
    return ApprovalCard(approval: approval);
  },
)
```

#### 2. getRequestById(id)
```dart
Future<Map<String, dynamic>> getRequestById(String id) async {
  await _client.get('/approvals/requests/$id');
  
  final request = _requests.firstWhere(
    (r) => r['id'] == id,
    orElse: () => throw NotFoundException('الطلب غير موجود'),
  );
  
  return Map<String, dynamic>.from(request);
}
```

#### 3. approveRequest(requestId)
```dart
Future<void> approveRequest(String requestId) async {
  await _client.post(
    '/approvals/requests/$requestId/approve',
    canFail: true,
  );
  
  final request = await getRequestById(requestId);
  request['status'] = 'approved';
  request['approved_at'] = DateTime.now().toIso8601String();
}
```

**Usage:**
```dart
// In ApprovalsPage
Future<void> _approveRequest(Map<String, dynamic> approval) async {
  final confirmed = await _showConfirmDialog('تأكيد الموافقة', '...');
  
  if (confirmed == true) {
    try {
      final api = MockApprovalsApi();
      await api.approveRequest(approval['id']);
      
      ExceptionHandler.showSuccessSnackBar(context, 'تمت الموافقة بنجاح');
      
      // Refresh list
      setState(() => _loadApprovals());
    } catch (e) {
      ExceptionHandler.showErrorSnackBar(context, 'فشلت الموافقة: $e');
    }
  }
}
```

#### 4. rejectRequest(requestId, reason)
```dart
Future<void> rejectRequest(String requestId, String reason) async {
  await _client.post(
    '/approvals/requests/$requestId/reject',
    body: {'reason': reason},
    canFail: true,
  );
  
  final request = await getRequestById(requestId);
  request['status'] = 'rejected';
  request['rejected_at'] = DateTime.now().toIso8601String();
  request['rejection_reason'] = reason;
}
```

**Usage:**
```dart
// In ApprovalsPage
Future<void> _rejectRequest(Map<String, dynamic> approval) async {
  final reason = await _showRejectDialog();
  
  if (reason != null && reason.isNotEmpty) {
    try {
      final api = MockApprovalsApi();
      await api.rejectRequest(approval['id'], reason);
      
      ExceptionHandler.showSuccessSnackBar(context, 'تم الرفض');
    } catch (e) {
      ExceptionHandler.showErrorSnackBar(context, 'فشل الرفض: $e');
    }
  }
}
```

---

## 🏗️ Clean Architecture Flow

### Layer 1: Presentation (UI + BLoC)

```dart
// InstallmentsSimplePage
class InstallmentsSimplePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InstallmentsListCubit(), // ✅ Create Cubit
      child: BlocBuilder<InstallmentsListCubit, InstallmentsListState>(
        builder: (context, state) {
          if (state is InstallmentsListLoading) {
            return LoadingWidget();
          }
          if (state is InstallmentsListLoaded) {
            return ListView.builder(
              itemCount: state.contracts.length,
              itemBuilder: (context, index) {
                return ContractCard(contract: state.contracts[index]);
              },
            );
          }
          return ErrorWidget();
        },
      ),
    );
  }
}
```

### Layer 2: Business Logic (Cubit)

```dart
// InstallmentsListCubit
class InstallmentsListCubit extends Cubit<InstallmentsListState> {
  final MockPaymentsApi _api = MockPaymentsApi(); // ✅ Inject API
  
  InstallmentsListCubit() : super(InstallmentsListLoading()) {
    loadInstallments();
  }
  
  Future<void> loadInstallments() async {
    try {
      emit(InstallmentsListLoading());
      final contracts = await _api.getAllContracts(); // ✅ Call API
      emit(InstallmentsListLoaded(contracts));
    } catch (e) {
      emit(InstallmentsListError(
        message: e.toString(),
        onRetry: loadInstallments,
      ));
    }
  }
}
```

### Layer 3: Data (Mock API)

```dart
// MockPaymentsApi
class MockPaymentsApi {
  final MockApiClient _client = MockApiClient(); // ✅ HTTP simulation
  final List<Map<String, dynamic>> _contracts = []; // ✅ In-memory data
  
  Future<List<Map<String, dynamic>>> getAllContracts() async {
    await _client.get('/payments/contracts'); // ✅ Simulate delay
    return List<Map<String, dynamic>>.from(_contracts); // ✅ Return data
  }
}
```

---

## 🔄 Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ InstallmentsSimplePage (Widget)                     │   │
│  │  - Shows UI                                         │   │
│  │  - Listens to BLoC state                           │   │
│  └─────────────────────┬───────────────────────────────┘   │
│                        │ BlocBuilder                        │
│                        ▼                                     │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ InstallmentsListCubit (BLoC)                        │   │
│  │  - Manages state                                    │   │
│  │  - Calls API                                        │   │
│  │  - Handles errors                                   │   │
│  └─────────────────────┬───────────────────────────────┘   │
└────────────────────────┼───────────────────────────────────┘
                         │ async/await
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ MockPaymentsApi                                     │   │
│  │  - Simulates HTTP calls                            │   │
│  │  - Returns mock data                               │   │
│  │  - Validates input                                 │   │
│  │  - Throws exceptions                               │   │
│  └─────────────────────┬───────────────────────────────┘   │
│                        │                                     │
│                        ▼                                     │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ MockApiClient                                       │   │
│  │  - Simulates network delay                         │   │
│  │  - Random failures                                 │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎯 Integration Examples

### Example 1: Load Contracts List

```dart
// 1. User opens /installments
context.go('/installments');

// 2. InstallmentsSimplePage creates Cubit
BlocProvider(
  create: (_) => InstallmentsListCubit(), // Auto loads
  child: ...,
)

// 3. Cubit loads data
Future<void> loadInstallments() async {
  emit(InstallmentsListLoading()); // Show loading
  
  final contracts = await _api.getAllContracts(); // API call
  
  emit(InstallmentsListLoaded(contracts)); // Show data
}

// 4. Widget rebuilds with data
BlocBuilder<InstallmentsListCubit, InstallmentsListState>(
  builder: (context, state) {
    if (state is InstallmentsListLoaded) {
      return ListView.builder(...); // ✅ Show list
    }
  },
)
```

### Example 2: Record Payment

```dart
// 1. User enters amount in Numpad
_onNumberPressed('5');
_onNumberPressed('0');
_onNumberPressed('0');
// displayAmount = '500.00'

// 2. User clicks "تسجيل الدفع"
await _recordPayment('installment');

// 3. API validates and records
await _api.recordPayment(
  contractId: 'E1',
  amount: 500.00,
  type: 'installment',
);

// 4. Contract updated in memory
contract['paid_amount'] += 500.00;
contract['remaining_amount'] -= 500.00;
contract['status'] = remaining <= 0 ? 'completed' : 'active';

// 5. UI shows success
setState(() => _paymentSuccess = true);
ExceptionHandler.showSuccessSnackBar(context, 'تم حفظ التحصيل');

// 6. Data refreshed
await _loadContract(); // ✅ Reload
```

### Example 3: Approve Request

```dart
// 1. User views approval D1 in PageView
PageView.builder(
  itemBuilder: (context, index) {
    final approval = approvals[index]; // D1
    return ApprovalCard(approval: approval);
  },
)

// 2. User clicks "موافقة" button
onPressed: () => _approveRequest(approval),

// 3. Confirm dialog shown
final confirmed = await _showConfirmDialog('تأكيد الموافقة', '...');

// 4. API updates status
await api.approveRequest('D1');
request['status'] = 'approved';

// 5. Success message
ExceptionHandler.showSuccessSnackBar(context, 'تمت الموافقة بنجاح');

// 6. List refreshed
setState(() => _loadApprovals()); // ✅ Reload
```

---

## 🚨 Exception Handling

### Try-Catch Pattern

```dart
try {
  emit(LoadingState());
  final data = await _api.getData();
  emit(LoadedState(data));
} on NetworkException catch (e) {
  emit(ErrorState('خطأ في الاتصال بالشبكة'));
} on ValidationException catch (e) {
  emit(ErrorState(e.message));
} on NotFoundException catch (e) {
  emit(ErrorState('البيانات غير موجودة'));
} catch (e) {
  emit(ErrorState('حدث خطأ غير متوقع'));
}
```

### User Feedback

```dart
// Success
ExceptionHandler.showSuccessSnackBar(context, 'تمت العملية بنجاح');

// Warning
ExceptionHandler.showWarningSnackBar(context, 'تحذير: ...');

// Error
ExceptionHandler.showErrorSnackBar(context, 'خطأ: ...');

// Error Dialog
ExceptionHandler.showErrorDialog(context, error);
```

---

## ✅ Integration Checklist

### MockPaymentsApi (Installments)
- [x] getAllContracts() ✅
- [x] getContract(id) ✅
- [x] recordPayment() ✅
- [x] payFullAmount() ✅
- [x] createInstallmentContract() ✅
- [x] cancelContract() ✅
- [x] Connected to InstallmentsListCubit ✅
- [x] Connected to InstallmentPaymentPage ✅
- [x] Exception handling ✅
- [x] Success/Error feedback ✅

### MockApprovalsApi (Approvals)
- [x] getRequests() ✅
- [x] getRequestById() ✅
- [x] approveRequest() ✅
- [x] rejectRequest() ✅
- [x] createRequest() ✅
- [x] getNotifications() ✅
- [x] getPendingCount() ✅
- [x] Connected to ApprovalsPage ✅
- [x] PageView with D1-D4 ✅
- [x] Dialogs and confirmations ✅

---

## 🎉 الخلاصة

```
✅ Mock APIs: 5 APIs متكاملة
✅ Data Records: 10+ contracts, 4+ approvals
✅ Methods: 20+ API methods
✅ Clean Architecture: 3 layers
✅ BLoC State Management: متكامل
✅ Exception Handling: شامل
✅ User Feedback: Success/Warning/Error
✅ Navigation: Router + MaterialPageRoute
✅ Responsive Design: Mobile/Tablet/Desktop
✅ Code Quality: Formatted, tested
```

---

<div align="center">

**✅ جميع الميزات متصلة بـ Mock APIs بنجاح!**

**Clean Architecture | BLoC | Exception Handling | Complete Integration**

</div>
