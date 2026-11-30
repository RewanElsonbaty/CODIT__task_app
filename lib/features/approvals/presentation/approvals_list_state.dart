part of 'approvals_list_cubit.dart';

sealed class ApprovalsListState extends Equatable {
  const ApprovalsListState();

  @override
  List<Object?> get props => [];
}

/// حالة أولية
class ApprovalsListInitial extends ApprovalsListState {}

/// جارٍ التحميل
class ApprovalsListLoading extends ApprovalsListState {}

/// تم التحميل بنجاح
class ApprovalsListLoaded extends ApprovalsListState {
  final List<Map<String, dynamic>> requests;

  const ApprovalsListLoaded({required this.requests});

  @override
  List<Object?> get props => [requests];
}

/// خطأ
class ApprovalsListError extends ApprovalsListState {
  final String message;

  const ApprovalsListError({required this.message});

  @override
  List<Object?> get props => [message];
}
