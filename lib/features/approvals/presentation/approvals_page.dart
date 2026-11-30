import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/utils/exception_handler.dart';
import 'approvals_cubit.dart';
import 'approval_details_screen.dart';
import '../data/mock_approvals_api.dart';

class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApprovalsCubit(),
      child: const _ApprovalsPageContent(),
    );
  }
}

class _ApprovalsPageContent extends StatelessWidget {
  const _ApprovalsPageContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.3),
                    AppColors.primary.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.approval,
                size: 24,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'موافقات صاحب المحل - رجي ما في فيديو المظهر',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        actions: [
          BlocBuilder<ApprovalsCubit, ApprovalsState>(
            builder: (context, state) {
              if (state is ApprovalsLoaded && state.isFromCache) {
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Tooltip(
                    message: 'البيانات من الذاكرة المؤقتة',
                    child: Icon(
                      Icons.cloud_off,
                      color: Colors.orange[300],
                      size: 20,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.home, color: AppColors.goldenNeon),
            onPressed: () => context.go('/home'),
            tooltip: 'الصفحة الرئيسية',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<ApprovalsCubit, ApprovalsState>(
        builder: (context, state) {
          if (state is ApprovalsLoading) {
            return const ShimmerApprovalsList();
          }

          if (state is ApprovalsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error,
                    size: 64,
                    color: AppColors.errorLight,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'حدث خطأ: ${state.message}',
                    style: const TextStyle(color: AppColors.errorLight),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed:
                        state.onRetry ??
                        () => context.read<ApprovalsCubit>().loadApprovals(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldenNeon,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is ApprovalsLoaded) {
            final cubit = context.read<ApprovalsCubit>();
            final filteredApprovals = cubit.getFilteredApprovals();

            return Column(
              children: [
                // فلاتر
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.card,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(context, 'الكل', state.selectedFilter),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          context,
                          'قيد الانتظار',
                          state.selectedFilter,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          context,
                          'موافق عليها',
                          state.selectedFilter,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          context,
                          'مرفوضة',
                          state.selectedFilter,
                        ),
                      ],
                    ),
                  ),
                ),

                // قائمة الموافقات الأفقية (PageView)
                Expanded(
                  child: filteredApprovals.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد موافقات',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => cubit.loadApprovals(),
                          color: AppColors.primary,
                          child: PageView.builder(
                            controller: PageController(viewportFraction: 0.85),
                            itemCount: filteredApprovals.length,
                            itemBuilder: (context, index) {
                              final approval = filteredApprovals[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 16,
                                ),
                                child: _buildApprovalCard(
                                  context,
                                  approval,
                                  cubit,
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    String selectedFilter,
  ) {
    final isSelected = selectedFilter == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        context.read<ApprovalsCubit>().filterApprovals(label);
      },
      selectedColor: AppColors.primary.withOpacity(0.3),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildApprovalCard(
    BuildContext context,
    Map<String, dynamic> approval,
    ApprovalsCubit cubit,
  ) {
    // استخراج البيانات
    final metadata = approval['metadata'] as Map<String, dynamic>?;
    final approvers = approval['approvers'] as List? ?? [];
    final metadataInfo = metadata?['info'] ?? '';
    final time = DateFormat(
      'HH:mm',
    ).format(DateTime.parse(approval['created_at']));

    // رسائل التحذير
    final warningMessage = metadata?['warning_message'] as String?;
    final errorMessage = metadata?['error_message'] as String?;
    final hasDiscount = (metadata?['discount_percentage'] ?? 0.0) > 0;

    return Card(
      color: AppColors.card,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primary.withOpacity(0.5), width: 2),
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: رقم الطلب والوقت
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  approval['id'],
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Status Badge
            _buildStatusBadge(approval['status']),

            const SizedBox(height: 12),

            // زر "تفاصيل الطلب"
            InkWell(
              onTap: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        ApprovalDetailsScreen(request: approval),
                  ),
                );
                if (result == true && context.mounted) {
                  cubit.loadApprovals();
                }
              },
              child: const Row(
                children: [
                  Text(
                    'تفاصيل الطلب',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_back, color: AppColors.primary, size: 20),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // قائمة الموافقين
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Requester
                    _buildPersonCard(
                      name: approval['requester_name'],
                      branch: approval['requester_branch'] ?? '',
                      amount: metadata?['original_price'] ?? 0.0,
                      description: approval['title'],
                      isRequester: true,
                    ),

                    const SizedBox(height: 16),

                    // Approvers
                    ...approvers.map((approver) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPersonCard(
                          name: approver['name'] ?? approver['role'],
                          branch: approver['branch'] ?? '',
                          amount: approver['amount'] ?? 0.0,
                          description: approval['title'],
                          isRequester: false,
                          status: approver['status'],
                        ),
                      );
                    }).toList(),

                    // Warning Message (أصفر)
                    if (warningMessage != null) ...[
                      const SizedBox(height: 12),
                      _buildAlertBox(
                        warningMessage,
                        Colors.amber,
                        Icons.warning_amber_rounded,
                      ),
                    ],

                    // Error Message (أحمر)
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      _buildAlertBox(
                        errorMessage,
                        Colors.red,
                        Icons.error_outline,
                      ),
                    ],

                    // Discount Alert
                    if (hasDiscount) ...[
                      const SizedBox(height: 12),
                      _buildAlertBox(
                        'تنبيه: الموافقة على خصم بنسبة ${metadata?['discount_percentage']}% من إجمالي المبلغ ${metadata?['original_price']} ج.م',
                        Colors.red,
                        Icons.discount,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Metadata في الأسفل
            if (metadataInfo.isNotEmpty) ...[
              const Divider(color: AppColors.textSecondary),
              const SizedBox(height: 8),
              Text(
                metadataInfo,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],

            // أزرار الموافقة والرفض
            if (approval['status'] == 'pending') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _showRejectConfirmation(context, approval, cubit),
                      icon: const Icon(Icons.close, size: 20),
                      label: const Text('رفض'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _showApproveConfirmation(context, approval, cubit),
                      icon: const Icon(Icons.check, size: 20),
                      label: const Text(
                        'موافقة',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.successDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // رسالة للطلبات الموافق عليها
            if (approval['status'] == 'approved') ...[
              const SizedBox(height: 12),
              _buildStatusMessage(
                'تمت الموافقة على هذا الطلب',
                AppColors.successDark,
                Icons.check_circle,
              ),
            ],

            // رسالة للطلبات المرفوضة
            if (approval['status'] == 'rejected') ...[
              const SizedBox(height: 12),
              _buildStatusMessage(
                'تم رفض هذا الطلب: ${approval['rejection_reason'] ?? 'لا يوجد سبب'}',
                AppColors.errorDark,
                Icons.cancel,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color statusColor;
    IconData statusIcon;
    String displayStatus;

    switch (status) {
      case 'pending':
        displayStatus = 'قيد الانتظار';
        statusColor = AppColors.warningDark;
        statusIcon = Icons.hourglass_empty;
        break;
      case 'approved':
        displayStatus = 'موافق عليها';
        statusColor = AppColors.successDark;
        statusIcon = Icons.check_circle;
        break;
      case 'rejected':
        displayStatus = 'مرفوضة';
        statusColor = AppColors.errorDark;
        statusIcon = Icons.cancel;
        break;
      default:
        displayStatus = status;
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, color: statusColor, size: 16),
          const SizedBox(width: 6),
          Text(
            displayStatus,
            style: TextStyle(
              color: statusColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonCard({
    required String name,
    required String branch,
    required double amount,
    required String description,
    required bool isRequester,
    String? status,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isRequester
              ? AppColors.primary.withOpacity(0.3)
              : AppColors.textSecondary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (!isRequester && status != null)
                _buildApproverStatusBadge(status),
            ],
          ),
          const SizedBox(height: 6),
          if (branch.isNotEmpty)
            Text(
              branch,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (amount > 0)
                Text(
                  'مبلغ ${amount.toStringAsFixed(2)} جنيه',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildApproverStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'approved':
        color = AppColors.successDark;
        text = '✓';
        break;
      case 'rejected':
        color = AppColors.errorDark;
        text = '✗';
        break;
      default:
        color = AppColors.warningDark;
        text = '⏳';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildAlertBox(String message, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: color, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMessage(String message, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showApproveConfirmation(
    BuildContext context,
    Map<String, dynamic> approval,
    ApprovalsCubit cubit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.goldenNeon, width: 2),
        ),
        title: const Text(
          'تأكيد الموافقة',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'هل أنت متأكد من الموافقة على هذا الطلب؟',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successDark,
            ),
            child: const Text('موافق'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        final api = MockApprovalsApi();
        await api.approveRequest(approval['id'], null);

        if (context.mounted) {
          ExceptionHandler.showSuccessSnackBar(
            context,
            'تمت الموافقة على الطلب بنجاح',
          );
          cubit.loadApprovals();
        }
      } catch (e) {
        if (context.mounted) {
          ExceptionHandler.showErrorSnackBar(context, 'فشلت الموافقة: $e');
        }
      }
    }
  }

  Future<void> _showRejectConfirmation(
    BuildContext context,
    Map<String, dynamic> approval,
    ApprovalsCubit cubit,
  ) async {
    final controller = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.goldenNeon, width: 2),
        ),
        title: const Text(
          'سبب الرفض',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'اكتب سبب رفض الطلب...',
            hintStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context, controller.text);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorDark,
            ),
            child: const Text('رفض'),
          ),
        ],
      ),
    );

    if (reason != null && reason.isNotEmpty && context.mounted) {
      try {
        final api = MockApprovalsApi();
        await api.rejectRequest(approval['id'], reason);

        if (context.mounted) {
          ExceptionHandler.showSuccessSnackBar(context, 'تم رفض الطلب بنجاح');
          cubit.loadApprovals();
        }
      } catch (e) {
        if (context.mounted) {
          ExceptionHandler.showErrorSnackBar(context, 'فشل رفض الطلب: $e');
        }
      }
    }
  }

  String _formatDate(String isoDate) {
    final date = DateTime.parse(isoDate);
    return DateFormat('yyyy-MM-dd').format(date);
  }
}
