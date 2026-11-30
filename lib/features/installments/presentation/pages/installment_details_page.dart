import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/piastres_extension.dart';
import '../../../../core/di/injection.dart';
import '../../data/mock_payments_api.dart';
import '../installment_details_cubit.dart';
import '../widgets/payment_bottom_sheet.dart';

/// صفحة تفاصيل القسط
/// E6, E7, E8, E9, E10, E11, E12 من Figma
class InstallmentDetailsPage extends StatelessWidget {
  final String contractId;

  const InstallmentDetailsPage({super.key, required this.contractId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          InstallmentDetailsCubit(getIt<MockPaymentsApi>())
            ..loadContractDetails(contractId),
      child: const _InstallmentDetailsView(),
    );
  }
}

class _InstallmentDetailsView extends StatelessWidget {
  const _InstallmentDetailsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: BlocConsumer<InstallmentDetailsCubit, InstallmentDetailsState>(
        listener: (context, state) {
          if (state is InstallmentDetailsError) {
            _showErrorSnackBar(context, state.message);
          } else if (state is PaymentRecorded) {
            _showSuccessDialog(context);
          } else if (state is RequestApproved) {
            _showSuccessDialog(context, message: 'تمت الموافقة على الطلب');
          } else if (state is RequestRejected) {
            _showSuccessDialog(context, message: 'تم رفض الطلب');
          }
        },
        builder: (context, state) {
          if (state is InstallmentDetailsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.goldenNeon),
            );
          }

          if (state is InstallmentDetailsError) {
            return _buildErrorView(context, state.message);
          }

          if (state is InstallmentDetailsLoaded) {
            return _buildContent(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar:
          BlocBuilder<InstallmentDetailsCubit, InstallmentDetailsState>(
            builder: (context, state) {
              if (state is! InstallmentDetailsLoaded)
                return const SizedBox.shrink();
              return _buildBottomBar(context, state);
            },
          ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.card,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'تفاصيل الطلب',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildContent(BuildContext context, InstallmentDetailsLoaded state) {
    final contract = state.contract;
    final dueInstallment = state.dueInstallment;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // بطاقة معلومات العميل
          _buildCustomerCard(contract),

          const SizedBox(height: 16),

          // بطاقة تفاصيل العقد
          _buildContractCard(contract),

          const SizedBox(height: 16),

          // بطاقة القسط المستحق
          if (dueInstallment != null) ...[
            _buildDueInstallmentCard(dueInstallment),
            const SizedBox(height: 16),
          ],

          // تحذيرات (إن وجدت)
          if (contract['status'] == 'overdue') ...[
            _buildWarningCard(
              'القسط متأخر منذ ${contract['days_overdue']} يوم',
              AppColors.errorLight,
            ),
            const SizedBox(height: 16),
          ],

          if (contract['status'] == 'at_risk') ...[
            _buildWarningCard(
              'العميل لديه تأخيرات متكررة - يحتاج متابعة',
              AppColors.warningLight,
            ),
            const SizedBox(height: 16),
          ],

          // ملاحظات
          _buildNotesCard(contract),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(Map<String, dynamic> contract) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.goldenNeon.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.goldenNeon.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.goldenNeon,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contract['customer_name'] ?? 'عميل',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'كود: ${contract['id']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(contract['status']),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.textSecondary, height: 1),
          const SizedBox(height: 16),

          // معلومات الاتصال
          Row(
            children: [
              Icon(Icons.phone, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                contract['customer_phone'] ?? 'لا يوجد',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContractCard(Map<String, dynamic> contract) {
    final totalAmount = (contract['total_amount_piastres'] as int?) ?? 0;
    final paidAmount = (contract['paid_piastres'] as int?) ?? 0;
    final remainingAmount = totalAmount - paidAmount;
    final progress = totalAmount > 0 ? paidAmount / totalAmount : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, color: AppColors.goldenNeon, size: 20),
              const SizedBox(width: 8),
              const Text(
                'تفاصيل العقد',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // إجمالي المبلغ
          _buildInfoRow('إجمالي المبلغ', totalAmount.toEGP(), isBold: true),

          const SizedBox(height: 12),

          // المدفوع
          _buildInfoRow(
            'المدفوع',
            paidAmount.toEGP(),
            valueColor: AppColors.successLight,
          ),

          const SizedBox(height: 12),

          // المتبقي
          _buildInfoRow(
            'المتبقي',
            remainingAmount.toEGP(),
            valueColor: remainingAmount > 0
                ? AppColors.warningLight
                : AppColors.successLight,
          ),

          const SizedBox(height: 16),

          // شريط التقدم
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1.0 ? AppColors.successLight : AppColors.goldenNeon,
              ),
            ),
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.textSecondary, height: 1),
          const SizedBox(height: 16),

          // معلومات إضافية
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSmallInfo(
                'عدد الأقساط',
                '${contract['total_installments'] ?? 0}',
                Icons.calendar_today,
              ),
              _buildSmallInfo(
                'قيمة القسط',
                (contract['installment_amount_piastres'] as int?)?.toEGP() ??
                    '0',
                Icons.payments,
              ),
              _buildSmallInfo(
                'تاريخ البدء',
                _formatDate(contract['start_date']),
                Icons.event,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDueInstallmentCard(Map<String, dynamic> installment) {
    final amount = (installment['amount_piastres'] as int?) ?? 0;
    final dueDate = installment['due_date'] as String?;
    final isPaid = installment['is_paid'] == true;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isPaid
              ? [
                  AppColors.successDark.withOpacity(0.3),
                  AppColors.successDark.withOpacity(0.1),
                ]
              : [
                  AppColors.warningDark.withOpacity(0.3),
                  AppColors.warningDark.withOpacity(0.1),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPaid
              ? AppColors.successLight.withOpacity(0.5)
              : AppColors.warningLight.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isPaid
                      ? AppColors.successLight.withOpacity(0.2)
                      : AppColors.warningLight.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isPaid ? Icons.check_circle : Icons.warning_amber_rounded,
                  color: isPaid
                      ? AppColors.successLight
                      : AppColors.warningLight,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPaid ? 'قسط مدفوع' : 'قسط مستحق',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isPaid
                            ? AppColors.successLight
                            : AppColors.warningLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تاريخ الاستحقاق: ${_formatDate(dueDate)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.textSecondary, height: 1),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'المبلغ المستحق',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              Text(
                amount.toEGP(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isPaid ? AppColors.successLight : AppColors.goldenNeon,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWarningCard(String message, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(Map<String, dynamic> contract) {
    final notes = contract['notes'] as String?;

    if (notes == null || notes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note, color: AppColors.textSecondary, size: 18),
              const SizedBox(width: 8),
              const Text(
                'ملاحظات',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            notes,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildSmallInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String? status) {
    Color color;
    String label;

    switch (status) {
      case 'active':
        color = AppColors.successLight;
        label = 'نشط';
        break;
      case 'overdue':
        color = AppColors.errorLight;
        label = 'متأخر';
        break;
      case 'at_risk':
        color = AppColors.warningLight;
        label = 'معرض للخطر';
        break;
      case 'completed':
        color = AppColors.successLight;
        label = 'مكتمل';
        break;
      default:
        color = AppColors.textSecondary;
        label = 'غير محدد';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.errorLight,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldenNeon,
            ),
            child: const Text('رجوع'),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'غير محدد';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.errorDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.successDark.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 64,
                color: AppColors.successLight,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              message ?? 'تم تسجيل السداد بنجاح',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldenNeon,
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, InstallmentDetailsLoaded state) {
    final contract = state.contract;
    final dueInstallment = state.dueInstallment;
    final status = contract['status'] as String?;

    // إذا كان هناك قسط مستحق وغير مدفوع
    final hasDuePayment =
        dueInstallment != null && dueInstallment['is_paid'] != true;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: _buildBottomButtons(
          context,
          status,
          hasDuePayment,
          contract,
          dueInstallment,
        ),
      ),
    );
  }

  Widget _buildBottomButtons(
    BuildContext context,
    String? status,
    bool hasDuePayment,
    Map<String, dynamic> contract,
    Map<String, dynamic>? dueInstallment,
  ) {
    // E8 - تأكيد وقبول التسليم
    if (status == 'pending_approval') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showRejectDialog(context, contract['id']),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppColors.errorLight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'رفض',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.errorLight,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () {
                context.read<InstallmentDetailsCubit>().approveRequest(
                  contract['id'],
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.successLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'تأكيد وقبول التسليم',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // E11 - تسجيل السداد
    if (hasDuePayment) {
      return ElevatedButton(
        onPressed: () {
          _showPaymentBottomSheet(
            context,
            contract['id'],
            dueInstallment!['amount_piastres'] as int,
          );
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppColors.successLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment, size: 20),
            SizedBox(width: 8),
            Text(
              'تسجيل السداد',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    // E12 - الموافقة على الطلبات
    if (status == 'pending_review') {
      return ElevatedButton(
        onPressed: () {
          context.read<InstallmentDetailsCubit>().approveRequest(
            contract['id'],
          );
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppColors.goldenNeon,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 20, color: AppColors.card),
            SizedBox(width: 8),
            Text(
              'الموافقة على الطلبات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.card,
              ),
            ),
          ],
        ),
      );
    }

    // F4 - لا تقبل
    if (status == 'requires_action') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showRejectDialog(context, contract['id']),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppColors.errorLight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'لا تقبل',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.errorLight,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                context.read<InstallmentDetailsCubit>().approveRequest(
                  contract['id'],
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.successLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'موافق',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // لا توجد أزرار
    return const SizedBox.shrink();
  }

  void _showPaymentBottomSheet(
    BuildContext context,
    String contractId,
    int amountPiastres,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: context.read<InstallmentDetailsCubit>(),
        child: PaymentBottomSheet(
          contractId: contractId,
          dueAmountPiastres: amountPiastres,
        ),
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String contractId) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.close, color: AppColors.errorLight),
            const SizedBox(width: 12),
            const Text('رفض الطلب', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'الرجاء إدخال سبب الرفض',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'اكتب السبب هنا...',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isNotEmpty) {
                context.read<InstallmentDetailsCubit>().rejectRequest(
                  contractId,
                  reason,
                );
                Navigator.pop(dialogContext);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorLight,
            ),
            child: const Text('تأكيد الرفض'),
          ),
        ],
      ),
    );
  }
}
