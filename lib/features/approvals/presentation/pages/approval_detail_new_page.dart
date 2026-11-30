import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/piastres_extension.dart';
import '../../../../core/di/injection.dart';
import '../../data/mock_approvals_api.dart';
import '../../domain/entities/approval_request.dart';
import '../approval_detail_cubit.dart';
import '../approval_detail_state.dart';

/// صفحة تفاصيل طلب الموافقة
/// E2-E6, F2, F5-F12 من Figma
class ApprovalDetailNewPage extends StatelessWidget {
  final String requestId;

  const ApprovalDetailNewPage({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ApprovalDetailCubit(getIt<MockApprovalsApi>())
            ..loadRequestDetails(requestId),
      child: const _ApprovalDetailView(),
    );
  }
}

class _ApprovalDetailView extends StatelessWidget {
  const _ApprovalDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: BlocConsumer<ApprovalDetailCubit, ApprovalDetailState>(
        listener: (context, state) {
          if (state is ApprovalDetailError) {
            _showErrorSnackBar(context, state.message);
          } else if (state is ApprovalDetailApproved) {
            _showSuccessDialog(context, 'تمت الموافقة بنجاح');
          } else if (state is ApprovalDetailRejected) {
            _showSuccessDialog(context, 'تم رفض الطلب');
          }
        },
        builder: (context, state) {
          if (state is ApprovalDetailLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.goldenNeon),
            );
          }

          if (state is ApprovalDetailError) {
            return _buildErrorView(context, state.message);
          }

          if (state is ApprovalDetailLoaded) {
            return _buildContent(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar:
          BlocBuilder<ApprovalDetailCubit, ApprovalDetailState>(
            builder: (context, state) {
              if (state is! ApprovalDetailLoaded)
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

  Widget _buildContent(BuildContext context, ApprovalDetailLoaded state) {
    final request = state.request;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // بطاقة معلومات الطلب
          _buildRequestInfoCard(request),

          const SizedBox(height: 16),

          // بطاقة التفاصيل
          _buildDetailsCard(request),

          const SizedBox(height: 16),

          // رسائل التحذير/المعلومات
          if (request.details['requires_urgent_action'] == true)
            _buildWarningCard(
              'هذا الطلب يحتاج إلى موافقة عاجلة',
              AppColors.errorLight,
              Icons.warning_amber_rounded,
            ),

          if (request.details['needs_review'] == true) ...[
            const SizedBox(height: 16),
            _buildInfoCard(
              'يرجى مراجعة التفاصيل قبل الموافقة',
              Colors.blue,
              Icons.info_outline,
            ),
          ],

          if (request.details['discount_exceeds_limit'] == true) ...[
            const SizedBox(height: 16),
            _buildWarningCard(
              'الخصم يتجاوز الحد المسموح (${request.details['discount_percentage']}%)',
              AppColors.warningLight,
              Icons.percent,
            ),
          ],

          const SizedBox(height: 16),

          // ملاحظات
          if (request.reviewNotes != null && request.reviewNotes!.isNotEmpty)
            _buildNotesCard(request.reviewNotes!),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildRequestInfoCard(ApprovalRequest request) {
    final type = request.type.name;
    final id = request.id;
    final status = request.status.name;
    final createdAt = request.createdAt;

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
                  color: _getTypeColor(type).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getTypeIcon(type),
                  color: _getTypeColor(type),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTypeLabel(type),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'كود: $id',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(status),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.textSecondary, height: 1),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSmallInfo(
                Icons.access_time,
                'التاريخ',
                _formatDateTime(createdAt),
              ),
              _buildSmallInfo(
                Icons.person,
                'مقدم الطلب',
                request.requesterName,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(ApprovalRequest request) {
    final details = request.details;
    final amount = (details['amount_piastres'] as int?) ?? 0;
    final customerName = details['customer_name'] as String? ?? 'عميل';
    final type = request.type.name;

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
                'تفاصيل الطلب',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // العميل
          _buildDetailRow('العميل', customerName),

          const SizedBox(height: 12),

          // المبلغ
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  AppColors.goldenNeon.withOpacity(0.2),
                  AppColors.goldenNeon.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.goldenNeon.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getAmountLabel(type),
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
                Text(
                  amount.toEGP(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldenNeon,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // معلومات إضافية حسب النوع
          if (type == 'discount' && details['discount_percentage'] != null) ...[
            const Divider(color: AppColors.textSecondary, height: 1),
            const SizedBox(height: 16),
            _buildDetailRow('نسبة الخصم', '${details['discount_percentage']}%'),
          ],

          if (details['reason'] != null) ...[
            const SizedBox(height: 12),
            _buildDetailRow('السبب', details['reason'] as String),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }

  Widget _buildWarningCard(String message, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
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

  Widget _buildInfoCard(String message, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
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

  Widget _buildNotesCard(String notes) {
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

  Widget _buildSmallInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'pending':
        color = AppColors.warningLight;
        label = 'قيد الانتظار';
        break;
      case 'approved':
        color = AppColors.successLight;
        label = 'تمت الموافقة';
        break;
      case 'rejected':
        color = AppColors.errorLight;
        label = 'مرفوض';
        break;
      case 'in_review':
        color = Colors.blue;
        label = 'قيد المراجعة';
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

  Widget _buildBottomBar(BuildContext context, ApprovalDetailLoaded state) {
    final request = state.request;
    final status = request.status.name;
    final details = request.details;
    final requiresUrgentAction = details['requires_urgent_action'] == true;
    final needsReview = details['needs_review'] == true;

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
        child: _buildButtons(
          context,
          status,
          request.id,
          requiresUrgentAction,
          needsReview,
        ),
      ),
    );
  }

  Widget _buildButtons(
    BuildContext context,
    String status,
    String requestId,
    bool requiresUrgentAction,
    bool needsReview,
  ) {
    // E2, E3: زر موافق
    if (status == 'pending' && !requiresUrgentAction && !needsReview) {
      return ElevatedButton(
        onPressed: () => _approveRequest(context, requestId),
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
            Icon(Icons.check_circle, size: 20),
            SizedBox(width: 8),
            Text(
              'موافق',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    // E4, E5, E6: إرسال الموافقات / تأكيد الموافقات / الموافقة على الطلب
    if (status == 'pending' && requiresUrgentAction) {
      return ElevatedButton(
        onPressed: () => _submitApproval(context, requestId),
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
            Icon(Icons.send, size: 20, color: AppColors.card),
            SizedBox(width: 8),
            Text(
              'إرسال الموافقات',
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

    // F2: لا تقبل السداد
    if (status == 'payment_pending') {
      return OutlinedButton(
        onPressed: () => _rejectPayment(context, requestId),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: AppColors.errorLight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.close, color: AppColors.errorLight, size: 20),
            SizedBox(width: 8),
            Text(
              'لا تقبل السداد',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.errorLight,
              ),
            ),
          ],
        ),
      );
    }

    // F7, F8, F11: أزرار موافق و رفض
    if (status == 'in_review' || needsReview) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showRejectDialog(context, requestId),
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
            child: ElevatedButton(
              onPressed: () => _approveRequest(context, requestId),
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

    // F9: تسجيل السداد
    if (status == 'approved_pending_payment') {
      return ElevatedButton(
        onPressed: () => _recordPayment(context, requestId),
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

    // F12: تم الإرسال (لا توجد أزرار)
    if (status == 'submitted') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.successDark.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: AppColors.successLight),
            SizedBox(width: 12),
            Text(
              'تم الإرسال بنجاح',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.successLight,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _approveRequest(BuildContext context, String requestId) {
    context.read<ApprovalDetailCubit>().approveRequest(requestId);
  }

  void _submitApproval(BuildContext context, String requestId) {
    context.read<ApprovalDetailCubit>().submitApproval(
      requestId,
      isApproved: true,
    );
  }

  void _rejectPayment(BuildContext context, String requestId) {
    _showRejectDialog(context, requestId);
  }

  void _recordPayment(BuildContext context, String requestId) {
    // Navigate to payment recording page or show bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('سيتم فتح صفحة تسجيل السداد'),
        backgroundColor: AppColors.successDark,
      ),
    );
  }

  void _showRejectDialog(BuildContext context, String requestId) {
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
                context.read<ApprovalDetailCubit>().rejectRequest(
                  requestId,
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

  void _showSuccessDialog(BuildContext context, String message) {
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
              message,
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

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'discount':
        return Icons.percent;
      case 'return':
        return Icons.keyboard_return;
      case 'cancellation':
        return Icons.cancel;
      case 'exchange':
        return Icons.swap_horiz;
      case 'payment':
        return Icons.payment;
      default:
        return Icons.approval;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'discount':
        return Colors.orange;
      case 'return':
        return Colors.blue;
      case 'cancellation':
        return Colors.red;
      case 'exchange':
        return Colors.purple;
      case 'payment':
        return Colors.green;
      default:
        return AppColors.goldenNeon;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'discount':
        return 'طلب خصم';
      case 'return':
      case 'productReturn':
        return 'طلب مرتجع';
      case 'cancellation':
      case 'transactionCancel':
        return 'طلب إلغاء';
      case 'exchange':
        return 'طلب تبديل';
      case 'payment':
        return 'طلب سداد';
      case 'largeTransaction':
        return 'معاملة كبيرة';
      case 'priceAdjustment':
        return 'تعديل سعر';
      case 'specialPermission':
        return 'صلاحيات خاصة';
      case 'creditLimitOverride':
        return 'تجاوز حد الائتمان';
      default:
        return 'طلب موافقة';
    }
  }

  String _getAmountLabel(String type) {
    switch (type) {
      case 'discount':
        return 'قيمة الخصم';
      case 'return':
      case 'productReturn':
        return 'قيمة المرتجع';
      case 'payment':
        return 'المبلغ المطلوب';
      default:
        return 'المبلغ';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
