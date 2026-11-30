import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/piastres_extension.dart';
import '../gold_sale_cubit.dart';

/// بطاقة ملخص الفاتورة
class InvoiceSummaryCard extends StatelessWidget {
  const InvoiceSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldSaleCubit, GoldSaleState>(
      builder: (context, state) {
        if (state is! InvoiceInProgress) {
          return const SizedBox.shrink();
        }

        final invoice = state.invoice;
        final hasItems = invoice.lineItems.isNotEmpty;

        if (!hasItems) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.card, AppColors.card.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldenNeon.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.goldenNeon.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.receipt,
                      color: AppColors.goldenNeon,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'ملخص الفاتورة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // المجموع الفرعي
              _buildSummaryRow(
                'المجموع الفرعي',
                invoice.subtotalPiastres.toEGP(),
                isSubtotal: true,
              ),

              const SizedBox(height: 12),

              // الخصم
              _buildDiscountRow(context, invoice),

              const SizedBox(height: 12),
              const Divider(color: AppColors.textSecondary, height: 1),
              const SizedBox(height: 12),

              // الإجمالي النهائي
              _buildSummaryRow(
                'الإجمالي',
                invoice.grandTotalPiastres.toEGP(),
                isTotal: true,
              ),

              const SizedBox(height: 16),

              // شريط التقدم
              _buildPaymentProgress(invoice),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isSubtotal = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.white : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppColors.goldenNeon : Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDiscountRow(BuildContext context, dynamic invoice) {
    final discountAmount = invoice.totalDiscountPiastres;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Text(
              'الخصم',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
        Row(
          children: [
            Text(
              discountAmount.toEGP(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.successLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentProgress(dynamic invoice) {
    final total = invoice.grandTotalPiastres;
    final paid = invoice.paidPiastres;
    final remaining = invoice.remainingPiastres;
    final progress = total > 0 ? (paid / total).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المدفوع',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  paid.toEGP(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.successLight,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'المتبقي',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  remaining.toEGP(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: remaining > 0
                        ? AppColors.errorLight
                        : AppColors.successLight,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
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
      ],
    );
  }

  void _showDiscountDialog(BuildContext context) {
    // تم حذف dialog الخصم لأنه يتم التعامل معه في مكان آخر
  }
}
