import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/data/mock_gold_sales_api.dart';
import '../../domain/gold_models.dart';
import '../gold_sale_cubit.dart';

/// الصفحة الرئيسية لفاتورة البيع - Flow كامل
class GoldInvoiceFlowPage extends StatelessWidget {
  const GoldInvoiceFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GoldSaleCubit(getIt<MockGoldSalesApi>())..startNew(),
      child: const _GoldInvoiceFlowView(),
    );
  }
}

class _GoldInvoiceFlowView extends StatefulWidget {
  const _GoldInvoiceFlowView();

  @override
  State<_GoldInvoiceFlowView> createState() => _GoldInvoiceFlowViewState();
}

class _GoldInvoiceFlowViewState extends State<_GoldInvoiceFlowView> {
  int _currentStep = 0; // 0: Search, 1: Details, 2: Payment

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: BlocConsumer<GoldSaleCubit, GoldSaleState>(
        listener: (context, state) {
          if (state is InvoiceError) {
            _showError(state.message);
          } else if (state is InvoiceCompleted) {
            _showSuccess();
          }
        },
        builder: (context, state) {
          if (state is InvoiceLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.goldenNeon),
            );
          }

          return _buildContent(state);
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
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
              Icons.shopping_bag,
              size: 20,
              color: AppColors.goldenNeon,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _getStepTitle(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        // Step indicator
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.goldenNeon.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'خطوة ${_currentStep + 1} من 3',
            style: const TextStyle(
              color: AppColors.goldenNeon,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'ابحث أو امسح القطعة';
      case 1:
        return 'تفاصيل القطعة';
      case 2:
        return 'الدفع والإتمام';
      default:
        return 'فاتورة بيع';
    }
  }

  Widget _buildContent(GoldSaleState state) {
    switch (_currentStep) {
      case 0:
        return _SearchAndScanScreen(
          onProductScanned: (barcode) => _handleProductScanned(barcode),
        );
      case 1:
        if (state is InvoiceInProgress && state.invoice.lineItems.isNotEmpty) {
          return _ProductDetailsScreen(
            lineItem: state.invoice.lineItems.last,
            onConfirm: () => _goToPayment(),
            onDelete: () => _deleteProduct(state.invoice.lineItems.last.id),
          );
        }
        return const Center(child: Text('لا توجد منتجات'));
      case 2:
        if (state is InvoiceInProgress) {
          return _PaymentScreen(
            invoice: state.invoice,
            onComplete: () => _completeSale(),
          );
        }
        return const Center(child: Text('خطأ في الفاتورة'));
      default:
        return const SizedBox.shrink();
    }
  }

  void _handleProductScanned(String barcode) async {
    final cubit = context.read<GoldSaleCubit>();
    await cubit.addProductByBarcode(barcode);
    
    final state = cubit.state;
    if (state is InvoiceInProgress && state.invoice.lineItems.isNotEmpty) {
      setState(() => _currentStep = 1);
    }
  }

  void _goToPayment() {
    setState(() => _currentStep = 2);
  }

  void _deleteProduct(String lineItemId) {
    context.read<GoldSaleCubit>().removeProduct(lineItemId);
    setState(() => _currentStep = 0);
  }

  void _completeSale() {
    context.read<GoldSaleCubit>().completeSale();
  }

  void _showError(String message) {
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

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'حسناً',
              style: TextStyle(color: AppColors.card, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 1: البحث والمسح
class _SearchAndScanScreen extends StatelessWidget {
  final Function(String) onProductScanned;

  const _SearchAndScanScreen({required this.onProductScanned});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Scanner Icon
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.goldenNeon.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_scanner,
                    size: 100,
                    color: AppColors.goldenNeon.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'امسح أو ابحث',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Scan Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openScanner(context),
                icon: const Icon(Icons.qr_code_scanner, size: 24),
                label: const Text(
                  'مسح الباركود',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldenNeon,
                  foregroundColor: AppColors.card,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Manual Search
            OutlinedButton.icon(
              onPressed: () => _openManualSearch(context),
              icon: const Icon(Icons.search, size: 20),
              label: const Text('بحث يدوي'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.goldenNeon,
                side: const BorderSide(color: AppColors.goldenNeon, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openScanner(BuildContext context) async {
    final barcode = await showDialog<String>(
      context: context,
      builder: (context) => _ScannerDialog(),
    );

    if (barcode != null && barcode.isNotEmpty) {
      onProductScanned(barcode);
    }
  }

  void _openManualSearch(BuildContext context) {
    // TODO: Implement manual search
  }
}

/// Scanner Dialog
class _ScannerDialog extends StatefulWidget {
  @override
  State<_ScannerDialog> createState() => _ScannerDialogState();
}

class _ScannerDialogState extends State<_ScannerDialog> {
  bool _isScanning = false;
  String? _scannedCode;

  final List<String> _mockBarcodes = [
    '1234567890123',
    '1234567890124',
    '1234567890128',
    '1234567890132',
    '1234567890136',
    '1234567890143',
  ];

  @override
  void initState() {
    super.initState();
    _startScanning();
  }

  void _startScanning() async {
    setState(() => _isScanning = true);
    await Future.delayed(const Duration(milliseconds: 2500));
    
    if (!mounted) return;
    
    final randomIndex = DateTime.now().millisecondsSinceEpoch % _mockBarcodes.length;
    final barcode = _mockBarcodes[randomIndex];
    
    setState(() {
      _isScanning = false;
      _scannedCode = barcode;
    });

    // Auto close after 1 second
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      Navigator.pop(context, barcode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      child: Container(
        height: 400,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isScanning ? AppColors.goldenNeon : Colors.grey,
            width: 3,
          ),
        ),
        child: Stack(
          children: [
            // Scanner animation
            if (_isScanning)
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScannerAnimationPainter(),
                ),
              ),

            // Center content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isScanning)
                    const CircularProgressIndicator(
                      color: AppColors.goldenNeon,
                      strokeWidth: 3,
                    ),
                  if (_scannedCode != null)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.successLight,
                      size: 64,
                    ),
                  const SizedBox(height: 16),
                  Text(
                    _isScanning
                        ? 'جارٍ المسح...'
                        : _scannedCode != null
                            ? 'تم المسح بنجاح'
                            : 'وجّه الكاميرا',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Corner indicators
            Positioned.fill(
              child: CustomPaint(
                painter: _CornerIndicatorsPainter(
                  color: _isScanning ? AppColors.goldenNeon : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 2: تفاصيل المنتج
class _ProductDetailsScreen extends StatelessWidget {
  final InvoiceLineItem lineItem;
  final VoidCallback onConfirm;
  final VoidCallback onDelete;

  const _ProductDetailsScreen({
    required this.lineItem,
    required this.onConfirm,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final product = lineItem.product;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Product Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldenNeon.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Product Image Placeholder
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.diamond,
                    size: 60,
                    color: AppColors.goldenNeon,
                  ),
                ),

                const SizedBox(height: 20),

                // Product Name
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // Product Code
                Text(
                  'كود: ${product.code}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),

                const Divider(height: 32, color: AppColors.textSecondary),

                // Details
                _buildDetailRow('العيار', '${product.karat.value} قيراط'),
                _buildDetailRow('الوزن القائم', '${product.grossWeightGrams.toStringAsFixed(2)} جم'),
                _buildDetailRow('وزن الفصوص', '${product.stonesWeightGrams.toStringAsFixed(2)} جم'),
                _buildDetailRow('الوزن الصافي', '${product.netWeightGrams.toStringAsFixed(2)} جم'),
                
                const Divider(height: 32, color: AppColors.textSecondary),

                // Price Details
                _buildDetailRow('سعر الجرام', '${lineItem.pricePerGram.toStringAsFixed(2)} ج.م', isPrice: true),
                _buildDetailRow('قيمة الذهب', '${lineItem.goldValue.toStringAsFixed(2)} ج.م', isPrice: true),
                _buildDetailRow('المصنعية', '${lineItem.makingCharge.toStringAsFixed(2)} ج.م', isPrice: true),
                _buildDetailRow('الضريبة (14%)', '${lineItem.tax.toStringAsFixed(2)} ج.م', isPrice: true),
                
                const SizedBox(height: 16),

                // Total
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.goldenNeon.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الإجمالي',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${lineItem.total.toStringAsFixed(2)} ج.م',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldenNeon,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showDeleteConfirmation(context),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('حذف القطعة'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.errorLight,
                    side: const BorderSide(color: AppColors.errorLight, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(Icons.arrow_forward, size: 20),
                  label: const Text('متابعة للدفع'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.goldenNeon,
                    foregroundColor: AppColors.card,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isPrice = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isPrice ? FontWeight.w600 : FontWeight.normal,
              color: isPrice ? AppColors.goldenNeon : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.delete_outline, color: AppColors.errorLight),
            const SizedBox(width: 12),
            const Text('حذف القطعة', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'هل تريد حذف هذه القطعة من الفاتورة؟',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorLight,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

/// Screen 3: الدفع
class _PaymentScreen extends StatefulWidget {
  final GoldInvoice invoice;
  final VoidCallback onComplete;

  const _PaymentScreen({
    required this.invoice,
    required this.onComplete,
  });

  @override
  State<_PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<_PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.cash;
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final remaining = widget.invoice.remaining;
    final canComplete = remaining <= 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.goldenNeon.withOpacity(0.2),
                  AppColors.goldenNeon.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildSummaryRow('الإجمالي', widget.invoice.grandTotal),
                _buildSummaryRow('المدفوع', widget.invoice.paid),
                const Divider(height: 24, color: Colors.white24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'المتبقي',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${remaining.toStringAsFixed(2)} ج.م',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: remaining > 0 ? AppColors.errorLight : AppColors.successLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Payment Method Selection
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'طريقة الدفع',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: PaymentMethod.values.map((method) {
                    final isSelected = _selectedMethod == method;
                    return ChoiceChip(
                      label: Text(method.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedMethod = method);
                        }
                      },
                      selectedColor: AppColors.goldenNeon,
                      backgroundColor: AppColors.background,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.card : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                // Amount Input
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    labelText: 'المبلغ',
                    labelStyle: TextStyle(color: AppColors.textSecondary),
                    hintText: remaining.toStringAsFixed(2),
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    suffixText: 'ج.م',
                    suffixStyle: const TextStyle(
                      color: AppColors.goldenNeon,
                      fontSize: 16,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Add Payment Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _addPayment,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('إضافة دفعة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldenNeon.withOpacity(0.2),
                      foregroundColor: AppColors.goldenNeon,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.goldenNeon),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Payments List
          if (widget.invoice.payments.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الدفعات المضافة',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.invoice.payments.asMap().entries.map((entry) {
                    final index = entry.key;
                    final payment = entry.value;
                    return _buildPaymentItem(payment, index);
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Complete Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: canComplete ? widget.onComplete : null,
              icon: const Icon(Icons.check_circle, size: 24),
              label: Text(
                canComplete ? 'إتمام البيع' : 'أكمل الدفع أولاً',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: canComplete ? AppColors.goldenNeon : Colors.grey,
                foregroundColor: AppColors.card,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: canComplete ? 4 : 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          Text(
            '${amount.toStringAsFixed(2)} ج.م',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentItem(Payment payment, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            _getPaymentIcon(payment.method),
            color: AppColors.goldenNeon,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.method.displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${payment.amount.toStringAsFixed(2)} ج.م',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            color: AppColors.errorLight,
            onPressed: () => _removePayment(index),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentIcon(PaymentMethod method) {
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

  void _addPayment() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showError('الرجاء إدخال مبلغ صحيح');
      return;
    }

    context.read<GoldSaleCubit>().addPaymentMethod(
          method: _selectedMethod,
          amount: amount,
        );

    _amountController.clear();
  }

  void _removePayment(int index) {
    context.read<GoldSaleCubit>().removePaymentMethod(index);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.errorDark,
      ),
    );
  }
}

/// Custom Painters
class _ScannerAnimationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.goldenNeon.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw scanning line
    final y = size.height / 2;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CornerIndicatorsPainter extends CustomPainter {
  final Color color;

  _CornerIndicatorsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final cornerLength = 30.0;

    // Top-left
    canvas.drawLine(Offset(0, cornerLength), Offset(0, 0), paint);
    canvas.drawLine(Offset(0, 0), Offset(cornerLength, 0), paint);

    // Top-right
    canvas.drawLine(Offset(size.width - cornerLength, 0), Offset(size.width, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), paint);

    // Bottom-left
    canvas.drawLine(Offset(0, size.height - cornerLength), Offset(0, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - cornerLength, size.height), Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - cornerLength), Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
