part of 'installment_details_cubit.dart';

sealed class InstallmentDetailsState extends Equatable {
  const InstallmentDetailsState();

  @override
  List<Object?> get props => [];
}

/// حالة أولية
class InstallmentDetailsInitial extends InstallmentDetailsState {}

/// جارٍ التحميل
class InstallmentDetailsLoading extends InstallmentDetailsState {}

/// تم التحميل بنجاح
class InstallmentDetailsLoaded extends InstallmentDetailsState {
  final Map<String, dynamic> contract;
  final Map<String, dynamic>? dueInstallment;

  const InstallmentDetailsLoaded({required this.contract, this.dueInstallment});

  @override
  List<Object?> get props => [contract, dueInstallment];
}

/// خطأ
class InstallmentDetailsError extends InstallmentDetailsState {
  final String message;

  const InstallmentDetailsError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// تم تسجيل السداد
class PaymentRecorded extends InstallmentDetailsState {
  final Map<String, dynamic> contract;

  const PaymentRecorded({required this.contract});

  @override
  List<Object?> get props => [contract];
}

/// تمت الموافقة
class RequestApproved extends InstallmentDetailsState {
  final Map<String, dynamic> contract;

  const RequestApproved({required this.contract});

  @override
  List<Object?> get props => [contract];
}

/// تم الرفض
class RequestRejected extends InstallmentDetailsState {
  final Map<String, dynamic> contract;

  const RequestRejected({required this.contract});

  @override
  List<Object?> get props => [contract];
}
