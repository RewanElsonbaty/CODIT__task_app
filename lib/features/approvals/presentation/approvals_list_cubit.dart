import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/mock_approvals_api.dart';

part 'approvals_list_state.dart';

/// Cubit لإدارة قائمة الموافقات
class ApprovalsListCubit extends Cubit<ApprovalsListState> {
  final MockApprovalsApi _api;

  ApprovalsListCubit(this._api) : super(ApprovalsListInitial());

  List<Map<String, dynamic>> _allRequests = [];
  String? _currentFilter;

  /// تحميل جميع طلبات الموافقة
  Future<void> loadApprovals() async {
    try {
      emit(ApprovalsListLoading());

      await Future.delayed(const Duration(milliseconds: 500));

      final requests = await _api.getAllRequests();

      _allRequests = requests;

      emit(ApprovalsListLoaded(requests: requests));
    } catch (e) {
      emit(ApprovalsListError(message: 'خطأ في تحميل الموافقات: $e'));
    }
  }

  /// تصفية الطلبات حسب الحالة
  void filterByStatus(String? status) {
    _currentFilter = status;
    _applyFilter();
  }

  /// تطبيق التصفية
  void _applyFilter() {
    List<Map<String, dynamic>> filtered = _allRequests;

    if (_currentFilter != null) {
      filtered = _allRequests
          .where((r) => r['status'] == _currentFilter)
          .toList();
    }

    emit(ApprovalsListLoaded(requests: filtered));
  }

  /// البحث في الطلبات
  void searchRequests(String query) {
    if (query.isEmpty) {
      _applyFilter();
      return;
    }

    final filtered = _allRequests.where((request) {
      final id = (request['id'] as String).toLowerCase();
      final requesterName = ((request['requester_name'] as String?) ?? '')
          .toLowerCase();
      final type = (request['type'] as String).toLowerCase();
      final searchQuery = query.toLowerCase();

      return id.contains(searchQuery) ||
          requesterName.contains(searchQuery) ||
          type.contains(searchQuery);
    }).toList();

    emit(ApprovalsListLoaded(requests: filtered));
  }
}
