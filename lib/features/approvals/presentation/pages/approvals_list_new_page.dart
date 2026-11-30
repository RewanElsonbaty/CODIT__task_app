import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/piastres_extension.dart';
import '../../../../core/di/injection.dart';
import '../../data/mock_approvals_api.dart';
import '../approvals_list_cubit.dart';

/// صفحة قائمة طلبات الموافقة الجديدة
/// E1, F1, F3 من Figma
class ApprovalsListNewPage extends StatelessWidget {
  const ApprovalsListNewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ApprovalsListCubit(getIt<MockApprovalsApi>())..loadApprovals(),
      child: const _ApprovalsListView(),
    );
  }
}

class _ApprovalsListView extends StatelessWidget {
  const _ApprovalsListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: BlocBuilder<ApprovalsListCubit, ApprovalsListState>(
        builder: (context, state) {
          if (state is ApprovalsListLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.goldenNeon),
            );
          }

          if (state is ApprovalsListError) {
            return _buildErrorView(context, state.message);
          }

          if (state is ApprovalsListLoaded) {
            return _buildContent(context, state);
          }

          return const SizedBox.shrink();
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
        'طلبات الموافقة',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list, color: AppColors.goldenNeon),
          onPressed: () => _showFilterDialog(context),
          tooltip: 'تصفية',
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, ApprovalsListLoaded state) {
    final requests = state.requests;

    if (requests.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<ApprovalsListCubit>().loadApprovals();
      },
      color: AppColors.goldenNeon,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final request = requests[index];
          return _buildApprovalCard(context, request);
        },
      ),
    );
  }

  Widget _buildApprovalCard(
    BuildContext context,
    Map<String, dynamic> request,
  ) {
    final id = request['id'] as String;
    final type = request['type'] as String;
    final amount = (request['amount_piastres'] as int?) ?? 0;
    final status = request['status'] as String;
    final customerName = request['customer_name'] as String? ?? 'عميل';
    final createdAt = request['created_at'] as String?;
    final priority = request['priority'] as String? ?? 'normal';

    return InkWell(
      onTap: () => _navigateToDetails(context, id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getPriorityColor(priority).withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _getTypeColor(type).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getTypeIcon(type),
                    color: _getTypeColor(type),
                    size: 20,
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'كود: $id',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(status),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(color: AppColors.textSecondary, height: 1),
            const SizedBox(height: 12),

            // Details
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(Icons.person, 'العميل', customerName),
                ),
                Expanded(
                  child: _buildInfoItem(
                    Icons.access_time,
                    'التاريخ',
                    _formatDate(createdAt),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Amount
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'المبلغ',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    amount.toEGP(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldenNeon,
                    ),
                  ),
                ],
              ),
            ),

            // Priority Badge
            if (priority == 'urgent') ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.errorLight.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.priority_high,
                      color: AppColors.errorLight,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'عاجل',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.errorLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.approval_outlined,
            size: 80,
            color: AppColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد طلبات موافقة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'جميع الطلبات تمت معالجتها',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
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
            onPressed: () {
              context.read<ApprovalsListCubit>().loadApprovals();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.goldenNeon,
            ),
            child: const Text('إعادة المحاولة'),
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
        return 'طلب مرتجع';
      case 'cancellation':
        return 'طلب إلغاء';
      case 'exchange':
        return 'طلب تبديل';
      case 'payment':
        return 'طلب سداد';
      default:
        return 'طلب موافقة';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'urgent':
        return AppColors.errorLight;
      case 'high':
        return AppColors.warningLight;
      default:
        return AppColors.textSecondary;
    }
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

  void _navigateToDetails(BuildContext context, String requestId) {
    context.push('/approvals/$requestId');
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'تصفية الطلبات',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterOption(context, 'الكل', null),
            _buildFilterOption(context, 'قيد الانتظار', 'pending'),
            _buildFilterOption(context, 'تمت الموافقة', 'approved'),
            _buildFilterOption(context, 'مرفوض', 'rejected'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(
    BuildContext context,
    String label,
    String? status,
  ) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: () {
        context.read<ApprovalsListCubit>().filterByStatus(status);
        Navigator.pop(context);
      },
    );
  }
}
