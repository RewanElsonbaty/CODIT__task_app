import 'package:equatable/equatable.dart';
import '../domain/entities/approval_request.dart';

abstract class ApprovalDetailState extends Equatable {
  const ApprovalDetailState();

  @override
  List<Object?> get props => [];
}

class ApprovalDetailInitial extends ApprovalDetailState {}

class ApprovalDetailLoading extends ApprovalDetailState {}

class ApprovalDetailLoaded extends ApprovalDetailState {
  final ApprovalRequest request;
  final String? message;

  const ApprovalDetailLoaded({required this.request, this.message});

  @override
  List<Object?> get props => [request, message];
}

class ApprovalDetailSubmitting extends ApprovalDetailState {
  final ApprovalRequest request;

  const ApprovalDetailSubmitting({required this.request});

  @override
  List<Object?> get props => [request];
}

class ApprovalDetailApproved extends ApprovalDetailState {
  final ApprovalRequest request;
  final String message;

  const ApprovalDetailApproved({required this.request, required this.message});

  @override
  List<Object?> get props => [request, message];
}

class ApprovalDetailRejected extends ApprovalDetailState {
  final ApprovalRequest request;
  final String message;

  const ApprovalDetailRejected({required this.request, required this.message});

  @override
  List<Object?> get props => [request, message];
}

class ApprovalDetailError extends ApprovalDetailState {
  final String message;
  final ApprovalRequest? request;

  const ApprovalDetailError({required this.message, this.request});

  @override
  List<Object?> get props => [message, request];
}
