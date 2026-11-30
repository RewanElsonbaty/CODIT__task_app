import 'dart:math';
import '../../../core/data/mock_api_client.dart';
import '../../../core/errors/exceptions.dart';

/// Mock Payments API - للدفعات والتحصيلات
class MockPaymentsApi {
  final MockApiClient _client = MockApiClient();
  final Random _random = Random();

  // Mock Installment Contracts Database
  final List<Map<String, dynamic>> _contracts = [];

  MockPaymentsApi() {
    _initializeMockData();
  }

  void _initializeMockData() {
    _contracts.addAll([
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
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 7))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 10))
            .toIso8601String(),
        'payments': [],
      },
      {
        'id': 'E2',
        'customer_name': 'سجل دفع آخر',
        'customer_phone': '01234567891',
        'total_amount': 2100.00,
        'paid_amount': 0.0,
        'remaining_amount': 2100.00,
        'installment_count': 3,
        'installment_amount': 700.00,
        'paid_installments': 0,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 15))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 15))
            .toIso8601String(),
        'payments': [],
      },
      {
        'id': 'E3',
        'customer_name': 'خالد الرسال',
        'customer_phone': '01234567892',
        'total_amount': 1200.00,
        'paid_amount': 1200.00,
        'remaining_amount': 0.0,
        'installment_count': 4,
        'installment_amount': 300.00,
        'paid_installments': 4,
        'next_payment_date': null,
        'status': 'completed',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 90))
            .toIso8601String(),
        'completed_at': DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
        'payments': [
          {
            'id': 'PAY_001',
            'amount': 300.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 60))
                .toIso8601String(),
            'type': 'installment',
          },
          {
            'id': 'PAY_002',
            'amount': 300.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 45))
                .toIso8601String(),
            'type': 'installment',
          },
          {
            'id': 'PAY_003',
            'amount': 300.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 30))
                .toIso8601String(),
            'type': 'installment',
          },
          {
            'id': 'PAY_004',
            'amount': 300.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 2))
                .toIso8601String(),
            'type': 'installment',
          },
        ],
      },
      {
        'id': 'E10',
        'customer_name': 'سيد عبد الرحمن',
        'customer_phone': '01234567893',
        'total_amount': 2100.00,
        'paid_amount': 700.00,
        'remaining_amount': 1400.00,
        'installment_count': 3,
        'installment_amount': 700.00,
        'paid_installments': 1,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 5))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 45))
            .toIso8601String(),
        'payments': [
          {
            'id': 'PAY_010',
            'amount': 700.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 30))
                .toIso8601String(),
            'type': 'installment',
          },
        ],
      },
      {
        'id': 'E11',
        'customer_name': 'علي محمد',
        'customer_phone': '01234567894',
        'total_amount': 1300.00,
        'paid_amount': 300.00,
        'remaining_amount': 1000.00,
        'installment_count': 4,
        'installment_amount': 325.00,
        'paid_installments': 1,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 3))
            .toIso8601String(),
        'status': 'active',
        'overdue': true,
        'created_at': DateTime.now()
            .subtract(const Duration(days: 50))
            .toIso8601String(),
        'payments': [
          {
            'id': 'PAY_011',
            'amount': 300.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 40))
                .toIso8601String(),
            'type': 'installment',
          },
        ],
      },
      {
        'id': 'E12',
        'customer_name': 'مصطفى وجيه ومحمد',
        'customer_phone': '01234567895',
        'total_amount': 1200.00,
        'paid_amount': 0.0,
        'remaining_amount': 1200.00,
        'installment_count': 4,
        'installment_amount': 300.00,
        'paid_installments': 0,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 10))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 5))
            .toIso8601String(),
        'note':
            'المبلغ الذي سيتم تحصيله 1,200 ج.م سيكون بقسط 1 من إجمالي 4 أقساط',
        'payments': [],
      },
      {
        'id': 'E13',
        'customer_name': 'أحمد حسن',
        'customer_phone': '01234567896',
        'total_amount': 2000.00,
        'paid_amount': 500.00,
        'remaining_amount': 1500.00,
        'installment_count': 4,
        'installment_amount': 500.00,
        'paid_installments': 1,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 8))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 35))
            .toIso8601String(),
        'payments': [
          {
            'id': 'PAY_013',
            'amount': 500.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 25))
                .toIso8601String(),
            'type': 'installment',
          },
        ],
      },
      {
        'id': 'E14',
        'customer_name': 'محمد رضا',
        'customer_phone': '01234567897',
        'total_amount': 300.00,
        'paid_amount': 0.0,
        'remaining_amount': 300.00,
        'installment_count': 3,
        'installment_amount': 100.00,
        'paid_installments': 0,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 12))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 8))
            .toIso8601String(),
        'payments': [],
      },
      {
        'id': 'E15',
        'customer_name': 'سعيد أحمد',
        'customer_phone': '01234567898',
        'total_amount': 1600.00,
        'paid_amount': 400.00,
        'remaining_amount': 1200.00,
        'installment_count': 4,
        'installment_amount': 400.00,
        'paid_installments': 1,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 6))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 40))
            .toIso8601String(),
        'payments': [
          {
            'id': 'PAY_015',
            'amount': 400.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 28))
                .toIso8601String(),
            'type': 'installment',
          },
        ],
      },
      {
        'id': 'E16',
        'customer_name': 'عبد الله عمر',
        'customer_phone': '01234567899',
        'total_amount': 2000.00,
        'paid_amount': 1000.00,
        'remaining_amount': 1000.00,
        'installment_count': 4,
        'installment_amount': 500.00,
        'paid_installments': 2,
        'next_payment_date': DateTime.now()
            .add(const Duration(days: 4))
            .toIso8601String(),
        'status': 'active',
        'created_at': DateTime.now()
            .subtract(const Duration(days: 55))
            .toIso8601String(),
        'payments': [
          {
            'id': 'PAY_016_1',
            'amount': 500.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 45))
                .toIso8601String(),
            'type': 'installment',
          },
          {
            'id': 'PAY_016_2',
            'amount': 500.00,
            'date': DateTime.now()
                .subtract(const Duration(days: 25))
                .toIso8601String(),
            'type': 'installment',
          },
        ],
      },
    ]);
  }

  /// الحصول على جميع العقود
  Future<List<Map<String, dynamic>>> getAllContracts() async {
    await _client.get('/payments/contracts');
    return List<Map<String, dynamic>>.from(_contracts);
  }

  /// الحصول على عقد معين
  Future<Map<String, dynamic>> getContract(String contractId) async {
    await _client.get('/payments/contracts/$contractId');

    final contract = _contracts.firstWhere(
      (c) => c['id'] == contractId,
      orElse: () => throw NotFoundException('العقد غير موجود'),
    );

    return Map<String, dynamic>.from(contract);
  }

  /// تسجيل دفعة جديدة
  Future<Map<String, dynamic>> recordPayment({
    required String contractId,
    required double amount,
    required String type, // 'installment', 'partial', 'full'
    String? notes,
  }) async {
    await _client.post(
      '/payments/record',
      body: {
        'contract_id': contractId,
        'amount': amount,
        'type': type,
        'notes': notes,
      },
      canFail: true,
    );

    final contractIndex = _contracts.indexWhere((c) => c['id'] == contractId);
    if (contractIndex == -1) {
      throw NotFoundException('العقد غير موجود');
    }

    final contract = _contracts[contractIndex];

    // التحقق من المبلغ
    if (amount <= 0) {
      throw ValidationException('المبلغ يجب أن يكون أكبر من صفر');
    }

    if (amount > contract['remaining_amount']) {
      throw ValidationException('المبلغ أكبر من المتبقي');
    }

    // إنشاء الدفعة
    final payment = {
      'id': 'PAY_${_random.nextInt(999999).toString().padLeft(6, '0')}',
      'amount': amount,
      'date': DateTime.now().toIso8601String(),
      'type': type,
      'notes': notes,
    };

    // تحديث العقد
    final payments = List<Map<String, dynamic>>.from(
      contract['payments'] ?? [],
    );
    payments.add(payment);

    contract['payments'] = payments;
    contract['paid_amount'] = (contract['paid_amount'] as double) + amount;
    contract['remaining_amount'] =
        (contract['remaining_amount'] as double) - amount;

    if (type == 'installment') {
      contract['paid_installments'] =
          (contract['paid_installments'] as int) + 1;
    }

    // تحديث الحالة
    if (contract['remaining_amount'] <= 0) {
      contract['status'] = 'completed';
      contract['completed_at'] = DateTime.now().toIso8601String();
    }

    return {'success': true, 'payment': payment, 'contract': contract};
  }

  /// تسديد المبلغ كاملاً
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

  /// إنشاء عقد قسط جديد
  Future<Map<String, dynamic>> createInstallmentContract({
    required String customerName,
    required String customerPhone,
    required double totalAmount,
    required int installmentCount,
    String? notes,
  }) async {
    await _client.post(
      '/payments/contracts',
      body: {
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'total_amount': totalAmount,
        'installment_count': installmentCount,
        'notes': notes,
      },
      canFail: true,
    );

    // التحقق
    if (totalAmount <= 0) {
      throw ValidationException('المبلغ الإجمالي يجب أن يكون أكبر من صفر');
    }

    if (installmentCount <= 0) {
      throw ValidationException('عدد الأقساط يجب أن يكون أكبر من صفر');
    }

    final contractId = 'E${_random.nextInt(999) + 1}';
    final installmentAmount = totalAmount / installmentCount;

    final contract = {
      'id': contractId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'total_amount': totalAmount,
      'paid_amount': 0.0,
      'remaining_amount': totalAmount,
      'installment_count': installmentCount,
      'installment_amount': installmentAmount,
      'paid_installments': 0,
      'next_payment_date': DateTime.now()
          .add(const Duration(days: 30))
          .toIso8601String(),
      'status': 'active',
      'created_at': DateTime.now().toIso8601String(),
      'notes': notes,
      'payments': [],
    };

    _contracts.add(contract);

    return {'success': true, 'contract': contract};
  }

  /// إلغاء عقد
  Future<Map<String, dynamic>> cancelContract({
    required String contractId,
    required String reason,
  }) async {
    await _client.post(
      '/payments/contracts/$contractId/cancel',
      body: {'reason': reason},
      canFail: true,
    );

    final contractIndex = _contracts.indexWhere((c) => c['id'] == contractId);
    if (contractIndex == -1) {
      throw NotFoundException('العقد غير موجود');
    }

    final contract = _contracts[contractIndex];
    contract['status'] = 'cancelled';
    contract['cancelled_at'] = DateTime.now().toIso8601String();
    contract['cancellation_reason'] = reason;

    return {'success': true, 'contract': contract};
  }

  /// الحصول على إحصائيات الدفعات
  Future<Map<String, dynamic>> getPaymentStatistics() async {
    await _client.get('/payments/statistics');

    final activeContracts = _contracts
        .where((c) => c['status'] == 'active')
        .toList();
    final completedContracts = _contracts
        .where((c) => c['status'] == 'completed')
        .toList();

    final totalRevenue = _contracts.fold<double>(
      0.0,
      (sum, c) => sum + (c['paid_amount'] as double),
    );

    final totalRemaining = activeContracts.fold<double>(
      0.0,
      (sum, c) => sum + (c['remaining_amount'] as double),
    );

    return {
      'success': true,
      'data': {
        'total_contracts': _contracts.length,
        'active_contracts': activeContracts.length,
        'completed_contracts': completedContracts.length,
        'total_revenue': totalRevenue,
        'total_remaining': totalRemaining,
      },
    };
  }

  /// مسح البيانات (للاختبار)
  void clearData() {
    _contracts.clear();
    _initializeMockData();
  }
}
