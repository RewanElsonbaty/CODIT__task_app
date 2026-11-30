import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/data/mock_gold_sales_api.dart';
import '../gold_sale_cubit.dart';
import '../widgets/invoice_summary_card.dart';
import '../widgets/product_search_section.dart';
import '../widgets/invoice_items_list.dart';
import '../widgets/payment_section.dart';

/// صفحة فاتورة البيع الجديدة
/// تصميم نظيف يطابق Figma مع Clean Architecture
class NewGoldInvoicePage extends StatelessWidget {
  const NewGoldInvoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GoldSaleCubit(getIt<MockGoldSalesApi>())..startNew(),
      child: const _NewGoldInvoiceView(),
    );
  }
}

class _NewGoldInvoiceView extends StatelessWidget {
  const _NewGoldInvoiceView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: BlocConsumer<GoldSaleCubit, GoldSaleState>(
        listener: (context, state) {
          if (state is InvoiceError) {
            _showErrorSnackBar(context, state.message);
          } else if (state is InvoiceCompleted) {
            _showSuccessDialog(context);
          }
        },
        builder: (context, state) {
          if (state is InvoiceLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.goldenNeon),
            );
          }

          return SafeArea(
            child: CustomScrollView(
              slivers: [
                // قسم البحث عن المنتجات
                SliverToBoxAdapter(child: ProductSearchSection()),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // قائمة المنتجات المضافة
                const SliverToBoxAdapter(child: InvoiceItemsList()),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // ملخص الفاتورة
                const SliverToBoxAdapter(child: InvoiceSummaryCard()),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // قسم الدفع
                const SliverToBoxAdapter(child: PaymentSection()),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(context),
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
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldenNeon.withOpacity(0.3),
                  AppColors.goldenNeon.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.receipt_long,
              size: 20,
              color: AppColors.goldenNeon,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'فاتورة بيع جديدة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        // زر المسودات
        BlocBuilder<GoldSaleCubit, GoldSaleState>(
          builder: (context, state) {
            if (state is! InvoiceInProgress) return const SizedBox.shrink();

            return IconButton(
              icon: const Icon(
                Icons.save_outlined,
                color: AppColors.goldenNeon,
              ),
              onPressed: () => _saveDraft(context),
              tooltip: 'حفظ كمسودة',
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return BlocBuilder<GoldSaleCubit, GoldSaleState>(
      builder: (context, state) {
        if (state is! InvoiceInProgress) return const SizedBox.shrink();

        final hasItems = state.invoice.lineItems.isNotEmpty;
        final canComplete =
            hasItems && state.invoice.totalPaid >= state.invoice.netTotal;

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
            child: Row(
              children: [
                // زر إلغاء
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showCancelDialog(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppColors.errorLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.errorLight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // زر إتمام البيع
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: canComplete
                        ? () => _completeInvoice(context)
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: canComplete
                          ? AppColors.goldenNeon
                          : AppColors.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: canComplete ? 3 : 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          canComplete
                              ? 'إتمام البيع'
                              : 'أضف منتجات وأكمل الدفع',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: canComplete
                                ? AppColors.card
                                : Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveDraft(BuildContext context) {
    final cubit = context.read<GoldSaleCubit>();
    cubit.saveDraft(); // ✅ اسم الـ method الصحيح

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            const Text('تم حفظ المسودة بنجاح'),
          ],
        ),
        backgroundColor: AppColors.successDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _completeInvoice(BuildContext context) {
    final cubit = context.read<GoldSaleCubit>();
    cubit.completeSale(); // ✅ اسم الـ method الصحيح
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'إلغاء الفاتورة',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'هل تريد إلغاء الفاتورة الحالية؟ سيتم فقد جميع البيانات.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لا'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorLight,
            ),
            child: const Text('نعم، إلغاء'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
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
            const Text(
              'تم إتمام البيع بنجاح',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'تم حفظ الفاتورة وطباعتها',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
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
            child: const Text('حسناً', style: TextStyle(color: AppColors.card)),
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
}
