import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/gold_models.dart';
import '../gold_sale_cubit.dart';

/// قسم الدفع
class PaymentSection extends StatelessWidget {
  const PaymentSection({super.key});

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
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.successDark.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.payment,
                      color: AppColors.successLight,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'الدفع',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.goldenNeon,
                    onPressed: () => _showAddPaymentDialog(context),
                    tooltip: 'إضافة دفعة',
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (invoice.payments.isEmpty)
                _buildEmptyPayments()
              else
                _buildPaymentsList(context, invoice.payments),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyPayments() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textSecondary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.payment,
            size: 48,
            color: AppColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'لم يتم إضافة أي دفعات بعد',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'اضغط على + لإضافة دفعة',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsList(BuildContext context, List<dynamic> payments) {
    return Column(
      children: List.generate(
        payments.length,
        (index) => _buildPaymentCard(context, payments[index], index),
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, dynamic payment, int index) {
    final methodIcon = _getPaymentMethodIcon(payment.method);
    final methodLabel = _getPaymentMethodLabel(payment.method);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.successLight.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.successDark.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(methodIcon, color: AppColors.successLight, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  methodLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (payment.reference?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(
                    payment.reference!,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                payment.amount.toEGP(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.successLight,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            color: AppColors.errorLight,
            onPressed: () => _removePayment(context, index),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentMethodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.money;
      case PaymentMethod.card:
        return Icons.credit_card;
      case PaymentMethod.transfer:
        return Icons.account_balance;
      case PaymentMethod.check:
        return Icons.check_box;
    }
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'نقدي';
      case PaymentMethod.card:
        return 'بطاقة';
      case PaymentMethod.transfer:
        return 'تحويل بنكي';
      case PaymentMethod.check:
        return 'شيك';
    }
  }

  void _showAddPaymentDialog(BuildContext context) {
    final amountController = TextEditingController();
    final referenceController = TextEditingController();
    PaymentMethod selectedMethod = PaymentMethod.cash;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.add_circle, color: AppColors.goldenNeon),
              const SizedBox(width: 12),
              const Text('إضافة دفعة', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // طريقة الدفع
                const Text(
                  'طريقة الدفع',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PaymentMethod.values.map((method) {
                    final isSelected = selectedMethod == method;
                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getPaymentMethodIcon(method),
                            size: 16,
                            color: isSelected ? AppColors.card : Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(_getPaymentMethodLabel(method)),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => selectedMethod = method);
                        }
                      },
                      selectedColor: AppColors.goldenNeon,
                      backgroundColor: AppColors.background,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.card : Colors.white,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                // المبلغ
                const Text(
                  'المبلغ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    suffixText: 'ج.م',
                    suffixStyle: const TextStyle(color: AppColors.goldenNeon),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // المرجع (اختياري)
                const Text(
                  'المرجع (اختياري)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: referenceController,
                  style: const TextStyle(color: Colors.white),
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    hintText: 'رقم المرجع أو الملاحظات',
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
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (amount > 0) {
                  context.read<GoldSaleCubit>().addPaymentMethod(
                    method: selectedMethod,
                    amount: amount,
                    reference: referenceController.text.trim().isEmpty
                        ? null
                        : referenceController.text.trim(),
                  );
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldenNeon,
              ),
              child: const Text(
                'إضافة',
                style: TextStyle(color: AppColors.card),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _removePayment(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'إزالة الدفعة',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'هل تريد إزالة هذه الدفعة؟',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('لا'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<GoldSaleCubit>().removePaymentMethod(index);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorLight,
            ),
            child: const Text('نعم، إزالة'),
          ),
        ],
      ),
    );
  }
}
