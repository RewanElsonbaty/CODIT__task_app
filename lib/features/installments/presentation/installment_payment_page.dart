import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/exception_handler.dart';
import '../../../core/utils/responsive_utils.dart';
import '../data/mock_payments_api.dart';

class InstallmentPaymentPage extends StatefulWidget {
  final String contractId;

  const InstallmentPaymentPage({super.key, required this.contractId});

  @override
  State<InstallmentPaymentPage> createState() => _InstallmentPaymentPageState();
}

class _InstallmentPaymentPageState extends State<InstallmentPaymentPage> {
  final MockPaymentsApi _api = MockPaymentsApi();
  final TextEditingController _amountController = TextEditingController();

  Map<String, dynamic>? _contract;
  bool _isLoading = true;
  bool _isProcessing = false;
  bool _paymentSuccess = false;
  String _displayAmount = '0.00';

  @override
  void initState() {
    super.initState();
    _loadContract();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadContract() async {
    setState(() => _isLoading = true);

    try {
      final contract = await _api.getContract(widget.contractId);
      if (mounted) {
        setState(() {
          _contract = contract;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ExceptionHandler.showErrorSnackBar(context, 'فشل تحميل البيانات: $e');
      }
    }
  }

  void _onNumberPressed(String number) {
    if (_paymentSuccess) return;
    setState(() {
      if (_displayAmount == '0.00' || _displayAmount == '0') {
        _displayAmount = number;
      } else {
        final cleaned = _displayAmount.replaceAll('.', '').replaceAll(',', '');
        _displayAmount = cleaned + number;
      }
      final value = double.tryParse(_displayAmount) ?? 0;
      _displayAmount = value.toStringAsFixed(2);
      _amountController.text = _displayAmount;
    });
  }

  void _onClearPressed() {
    if (_paymentSuccess) return;
    setState(() {
      _displayAmount = '0.00';
      _amountController.text = '';
    });
  }

  void _onBackspacePressed() {
    if (_paymentSuccess) return;
    setState(() {
      if (_displayAmount.length > 1) {
        final cleaned = _displayAmount.replaceAll('.', '');
        _displayAmount = cleaned.substring(0, cleaned.length - 1);
        final value = double.tryParse(_displayAmount) ?? 0;
        _displayAmount = value.toStringAsFixed(2);
      } else {
        _displayAmount = '0.00';
      }
      _amountController.text = _displayAmount;
    });
  }

  Future<void> _recordPayment(String type) async {
    if (_contract == null) return;
    final amount = double.tryParse(_displayAmount) ?? 0;
    if (amount <= 0) {
      ExceptionHandler.showWarningSnackBar(context, 'الرجاء إدخال مبلغ صحيح');
      return;
    }
    final remaining = _contract!['remaining_amount'] as double;
    if (amount > remaining) {
      ExceptionHandler.showWarningSnackBar(
        context,
        'المبلغ أكبر من المتبقي (${remaining.toStringAsFixed(2)} ج.م)',
      );
      return;
    }
    setState(() => _isProcessing = true);
    try {
      await _api.recordPayment(
        contractId: widget.contractId,
        amount: amount,
        type: type,
      );
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _paymentSuccess = true;
        });
        ExceptionHandler.showSuccessSnackBar(context, 'تم تسجيل الدفعة بنجاح');
        await _loadContract();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ExceptionHandler.showErrorSnackBar(context, 'فشل تسجيل الدفعة: $e');
      }
    }
  }

  Future<void> _payFullAmount() async {
    if (_contract == null) return;
    final confirmed = await _showConfirmDialog(
      'تسديد المبلغ كاملاً',
      'هل أنت متأكد من تسديد المبلغ المتبقي كاملاً (${_contract!['remaining_amount'].toStringAsFixed(2)} ج.م)؟',
    );
    if (confirmed != true) return;
    setState(() => _isProcessing = true);
    try {
      await _api.payFullAmount(contractId: widget.contractId);
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _paymentSuccess = true;
        });
        ExceptionHandler.showSuccessSnackBar(
          context,
          'تم تسديد المبلغ كاملاً بنجاح',
        );
        await _loadContract();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ExceptionHandler.showErrorSnackBar(context, 'فشل التسديد: $e');
      }
    }
  }

  Future<bool?> _showConfirmDialog(String title, String message) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.goldenNeon, width: 2),
        ),
        title: Text(
          title,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successDark,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = ResponsiveUtils.spacing(context);
    final tsSmall = ResponsiveUtils.textSizeSmall(context);
    final ts = ResponsiveUtils.textSizeMedium(context);
    final tsLarge = ResponsiveUtils.textSizeLarge(context);
    final icSize = ResponsiveUtils.iconSize(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.card,
          title: const Text('دفع قسط'),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_contract == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.card,
          title: const Text('دفع قسط'),
        ),
        body: const Center(
          child: Text(
            'العقد غير موجود',
            style: TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text(
          _contract!['customer_name'],
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context, _paymentSuccess),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_paymentSuccess) ...[
                Container(
                  padding: EdgeInsets.all(sp),
                  decoration: BoxDecoration(
                    color: AppColors.successDark.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.successDark, width: 2),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.successDark,
                        size: icSize,
                      ),
                      SizedBox(width: sp * 0.6),
                      Expanded(
                        child: Text(
                          'تم حفظ التحصيل',
                          style: TextStyle(
                            color: AppColors.successDark,
                            fontSize: tsLarge,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: sp),
              ],
              _buildInfoCard(sp, tsSmall, tsLarge),
              SizedBox(height: sp),
              _buildAmountDisplay(sp, tsSmall, tsLarge),
              SizedBox(height: sp),
              if (!_paymentSuccess) _buildNumpad(sp, ts),
              SizedBox(height: sp),
              _buildActionButtons(sp, ts, icSize),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(double sp, double tsSmall, double tsLarge) {
    return Container(
      padding: EdgeInsets.all(sp),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _contract!['id'],
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: tsSmall,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildStatusBadge(sp, tsSmall),
            ],
          ),
          Divider(color: AppColors.border, height: sp * 1.5),
          _buildInfoRow(
            sp,
            tsSmall,
            'المبلغ الإجمالي',
            '${(_contract!['total_amount'] as double).toStringAsFixed(2)} ج.م',
          ),
          SizedBox(height: sp * 0.5),
          _buildInfoRow(
            sp,
            tsSmall,
            'المدفوع',
            '${(_contract!['paid_amount'] as double).toStringAsFixed(2)} ج.م',
            color: AppColors.successDark,
          ),
          SizedBox(height: sp * 0.5),
          _buildInfoRow(
            sp,
            tsSmall,
            'المتبقي',
            '${(_contract!['remaining_amount'] as double).toStringAsFixed(2)} ج.م',
            color: AppColors.errorDark,
          ),
          SizedBox(height: sp * 0.5),
          _buildInfoRow(
            sp,
            tsSmall,
            'الأقساط',
            '${_contract!['paid_installments']} / ${_contract!['installment_count']}',
          ),
          SizedBox(height: sp * 0.5),
          _buildInfoRow(
            sp,
            tsSmall,
            'قيمة القسط',
            '${(_contract!['installment_amount'] as double).toStringAsFixed(2)} ج.م',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(double sp, double tsSmall) {
    final status = _contract!['status'] as String;
    final color = status == 'active'
        ? AppColors.successDark
        : status == 'completed'
        ? Colors.blue
        : AppColors.errorDark;
    final text = status == 'active'
        ? 'نشط'
        : status == 'completed'
        ? 'مكتمل'
        : 'ملغي';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: sp * 0.6, vertical: sp * 0.25),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: tsSmall * 0.85,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    double sp,
    double tsSmall,
    String label,
    String value, {
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: tsSmall),
        ),
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColors.textPrimary,
            fontSize: tsSmall,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountDisplay(double sp, double tsSmall, double tsLarge) {
    return Container(
      padding: EdgeInsets.all(sp * 1.25),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Column(
        children: [
          Text(
            'المبلغ المراد دفعه',
            style: TextStyle(color: AppColors.textSecondary, fontSize: tsSmall),
          ),
          SizedBox(height: sp * 0.5),
          Text(
            '$_displayAmount ج.م',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: tsLarge * 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumpad(double sp, double ts) {
    return Container(
      padding: EdgeInsets.all(sp),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildNumBtn('7', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('8', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('9', sp, ts),
            ],
          ),
          SizedBox(height: sp),
          Row(
            children: [
              _buildNumBtn('4', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('5', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('6', sp, ts),
            ],
          ),
          SizedBox(height: sp),
          Row(
            children: [
              _buildNumBtn('1', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('2', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('3', sp, ts),
            ],
          ),
          SizedBox(height: sp),
          Row(
            children: [
              _buildNumBtn('.', sp, ts),
              SizedBox(width: sp),
              _buildNumBtn('0', sp, ts),
              SizedBox(width: sp),
              _buildBackspaceBtn(sp, ts),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumBtn(String number, double sp, double ts) {
    return Expanded(
      child: ElevatedButton(
        onPressed: _paymentSuccess ? null : () => _onNumberPressed(number),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          padding: EdgeInsets.symmetric(vertical: sp * 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          number,
          style: TextStyle(fontSize: ts * 1.2, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildBackspaceBtn(double sp, double ts) {
    return Expanded(
      child: ElevatedButton(
        onPressed: _paymentSuccess ? null : _onBackspacePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.errorDark.withOpacity(0.2),
          foregroundColor: AppColors.errorDark,
          side: const BorderSide(color: AppColors.errorDark),
          padding: EdgeInsets.symmetric(vertical: sp * 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Icon(Icons.backspace, size: ts * 1.2),
      ),
    );
  }

  Widget _buildActionButtons(double sp, double ts, double icSize) {
    return Column(
      children: [
        if (!_paymentSuccess) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isProcessing ? null : () => _recordPayment('cash'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.successDark,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: sp),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: _isProcessing
                  ? SizedBox(
                      width: icSize * 0.8,
                      height: icSize * 0.8,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(Icons.payments, size: icSize),
              label: Text(
                'دفع نقدي',
                style: TextStyle(fontSize: ts, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: sp),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isProcessing
                  ? null
                  : () => _recordPayment('bank_transfer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: sp),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(Icons.account_balance, size: icSize),
              label: Text(
                'تحويل بنكي',
                style: TextStyle(fontSize: ts, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: sp),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isProcessing ? null : _payFullAmount,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 2),
                padding: EdgeInsets.symmetric(vertical: sp),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(Icons.monetization_on, size: icSize),
              label: Text(
                'تسديد المبلغ كاملاً',
                style: TextStyle(fontSize: ts, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: sp * 0.75),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _paymentSuccess ? null : _onClearPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.errorDark,
                side: const BorderSide(color: AppColors.errorDark),
                padding: EdgeInsets.symmetric(vertical: sp * 0.8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(Icons.clear, size: icSize * 0.9),
              label: Text('مسح', style: TextStyle(fontSize: ts * 0.9)),
            ),
          ),
        ] else ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: sp),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(Icons.arrow_back, size: icSize),
              label: Text(
                'العودة للقائمة',
                style: TextStyle(fontSize: ts, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
