import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/mock_approvals_api.dart';
import '../domain/entities/approval_request.dart';
import 'approval_detail_state.dart';

class ApprovalDetailCubit extends Cubit<ApprovalDetailState> {
  final MockApprovalsApi _approvalsApi;

  ApprovalDetailCubit(this._approvalsApi) : super(ApprovalDetailInitial());

  Future<void> loadRequestDetails(String requestId) async {
    emit(ApprovalDetailLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final requestMap = await _approvalsApi.getRequestById(requestId);
      if (requestMap != null) {
        final request = ApprovalRequest.fromJson(requestMap);
        emit(ApprovalDetailLoaded(request: request));
      } else {
        emit(const ApprovalDetailError(message: 'الطلب غير موجود'));
      }
    } catch (e) {
      emit(
        ApprovalDetailError(message: 'خطأ في تحميل التفاصيل: ${e.toString()}'),
      );
    }
  }

  Future<void> approveRequest(String requestId, {String? notes}) async {
    if (state is! ApprovalDetailLoaded) return;

    final currentState = state as ApprovalDetailLoaded;
    emit(ApprovalDetailSubmitting(request: currentState.request));

    try {
      await Future.delayed(const Duration(seconds: 1));
      final success = await _approvalsApi.approveRequest(requestId, notes);

      if (success) {
        final updatedRequest = currentState.request.copyWith(
          status: ApprovalStatus.approved,
          reviewedAt: DateTime.now(),
          reviewNotes: notes,
        );
        emit(
          ApprovalDetailApproved(
            request: updatedRequest,
            message: 'تمت الموافقة على الطلب بنجاح',
          ),
        );
      } else {
        emit(
          ApprovalDetailError(
            message: 'فشلت عملية الموافقة',
            request: currentState.request,
          ),
        );
      }
    } catch (e) {
      emit(
        ApprovalDetailError(
          message: 'خطأ في الموافقة: ${e.toString()}',
          request: currentState.request,
        ),
      );
    }
  }

  Future<void> rejectRequest(String requestId, String reason) async {
    if (state is! ApprovalDetailLoaded) return;

    final currentState = state as ApprovalDetailLoaded;
    emit(ApprovalDetailSubmitting(request: currentState.request));

    try {
      await Future.delayed(const Duration(seconds: 1));
      final success = await _approvalsApi.rejectRequest(requestId, reason);

      if (success) {
        final updatedRequest = currentState.request.copyWith(
          status: ApprovalStatus.rejected,
          reviewedAt: DateTime.now(),
          reviewNotes: reason,
        );
        emit(
          ApprovalDetailRejected(
            request: updatedRequest,
            message: 'تم رفض الطلب',
          ),
        );
      } else {
        emit(
          ApprovalDetailError(
            message: 'فشلت عملية الرفض',
            request: currentState.request,
          ),
        );
      }
    } catch (e) {
      emit(
        ApprovalDetailError(
          message: 'خطأ في الرفض: ${e.toString()}',
          request: currentState.request,
        ),
      );
    }
  }

  Future<void> submitApproval(
    String requestId, {
    required bool isApproved,
    String? notes,
  }) async {
    if (isApproved) {
      await approveRequest(requestId, notes: notes);
    } else {
      if (notes == null || notes.isEmpty) {
        emit(const ApprovalDetailError(message: 'يجب إدخال سبب الرفض'));
        return;
      }
      await rejectRequest(requestId, notes);
    }
  }

  Future<void> requestMoreInfo(String requestId, String infoRequest) async {
    if (state is! ApprovalDetailLoaded) return;

    final currentState = state as ApprovalDetailLoaded;
    emit(ApprovalDetailSubmitting(request: currentState.request));

    try {
      await Future.delayed(const Duration(seconds: 1));

      // Update request status to pending with info request
      final updatedRequest = currentState.request.copyWith(
        status: ApprovalStatus.pending,
        reviewNotes: 'طلب معلومات إضافية: $infoRequest',
      );

      emit(
        ApprovalDetailLoaded(
          request: updatedRequest,
          message: 'تم طلب المعلومات الإضافية',
        ),
      );
    } catch (e) {
      emit(
        ApprovalDetailError(
          message: 'خطأ في طلب المعلومات: ${e.toString()}',
          request: currentState.request,
        ),
      );
    }
  }

  Future<void> escalateRequest(
    String requestId,
    String escalationReason,
  ) async {
    if (state is! ApprovalDetailLoaded) return;

    final currentState = state as ApprovalDetailLoaded;
    emit(ApprovalDetailSubmitting(request: currentState.request));

    try {
      await Future.delayed(const Duration(seconds: 1));

      // Update request to escalated status
      final updatedRequest = currentState.request.copyWith(
        status: ApprovalStatus.inReview,
        reviewNotes: 'تم التصعيد: $escalationReason',
        priority: ApprovalPriority.high,
      );

      emit(
        ApprovalDetailLoaded(
          request: updatedRequest,
          message: 'تم تصعيد الطلب',
        ),
      );
    } catch (e) {
      emit(
        ApprovalDetailError(
          message: 'خطأ في التصعيد: ${e.toString()}',
          request: currentState.request,
        ),
      );
    }
  }

  void clearMessage() {
    if (state is ApprovalDetailLoaded) {
      final currentState = state as ApprovalDetailLoaded;
      emit(ApprovalDetailLoaded(request: currentState.request));
    }
  }

  void reset() {
    emit(ApprovalDetailInitial());
  }
}
