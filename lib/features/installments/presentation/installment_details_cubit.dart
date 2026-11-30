import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/mock_payments_api.dart';

part 'installment_details_state.dart';

/// Cubit لإدارة تفاصيل القسط
class InstallmentDetailsCubit extends Cubit<InstallmentDetailsState> {
  final MockPaymentsApi _api;

  InstallmentDetailsCubit(this._api) : super(InstallmentDetailsInitial());

  /// تحميل تفاصيل العقد
  Future<void> loadContractDetails(String contractId) async {
    try {
      emit(InstallmentDetailsLoading());

      await Future.delayed(const Duration(milliseconds: 500));

      final result = await _api.getContract(contractId);

      if (result['success'] == true) {
        final contract = result['data'] as Map<String, dynamic>;
        final installments =
            (contract['installments'] as List?)?.cast<Map<String, dynamic>>() ??
            [];

        // البحث عن القسط المستحق
        Map<String, dynamic>? dueInstallment;
        for (final installment in installments) {
          if (installment['is_paid'] != true) {
            dueInstallment = installment;
            break;
          }
        }

        emit(
          InstallmentDetailsLoaded(
            contract: contract,
            dueInstallment: dueInstallment,
          ),
        );
      } else {
        emit(
          InstallmentDetailsError(
            message: result['error'] ?? 'فشل تحميل التفاصيل',
          ),
        );
      }
    } catch (e) {
      emit(InstallmentDetailsError(message: 'خطأ في الاتصال بالخادم'));
    }
  }

  /// تسجيل السداد
  Future<void> recordPayment({
    required String contractId,
    required int amountPiastres,
    String? notes,
  }) async {
    final currentState = state;
    if (currentState is! InstallmentDetailsLoaded) return;

    try {
      emit(InstallmentDetailsLoading());

      final result = await _api.recordPayment(
        contractId: contractId,
        amount: amountPiastres / 100, // تحويل من قروش لجنيه
        type: 'installment', // نوع الدفعة
        notes: notes,
      );

      if (result['success'] == true) {
        emit(PaymentRecorded(contract: currentState.contract));
      } else {
        emit(
          InstallmentDetailsError(
            message: result['error'] ?? 'فشل تسجيل السداد',
          ),
        );
        // العودة للحالة السابقة بعد 2 ثانية
        await Future.delayed(const Duration(seconds: 2));
        emit(currentState);
      }
    } catch (e) {
      emit(InstallmentDetailsError(message: 'خطأ في تسجيل السداد'));
      await Future.delayed(const Duration(seconds: 2));
      emit(currentState);
    }
  }

  /// الموافقة على الطلب
  Future<void> approveRequest(String contractId) async {
    final currentState = state;
    if (currentState is! InstallmentDetailsLoaded) return;

    try {
      emit(InstallmentDetailsLoading());

      // هنا يمكن إضافة API call للموافقة
      await Future.delayed(const Duration(seconds: 1));

      emit(RequestApproved(contract: currentState.contract));
    } catch (e) {
      emit(InstallmentDetailsError(message: 'خطأ في الموافقة على الطلب'));
      await Future.delayed(const Duration(seconds: 2));
      emit(currentState);
    }
  }

  /// رفض الطلب
  Future<void> rejectRequest(String contractId, String reason) async {
    final currentState = state;
    if (currentState is! InstallmentDetailsLoaded) return;

    try {
      emit(InstallmentDetailsLoading());

      // هنا يمكن إضافة API call للرفض
      await Future.delayed(const Duration(seconds: 1));

      emit(RequestRejected(contract: currentState.contract));
    } catch (e) {
      emit(InstallmentDetailsError(message: 'خطأ في رفض الطلب'));
      await Future.delayed(const Duration(seconds: 2));
      emit(currentState);
    }
  }
}
