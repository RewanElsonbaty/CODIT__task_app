import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../gold_sale_cubit.dart';

/// قسم البحث عن المنتجات
class ProductSearchSection extends StatelessWidget {
  ProductSearchSection({super.key});

  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search, color: AppColors.goldenNeon, size: 20),
              const SizedBox(width: 8),
              const Text(
                'البحث عن منتج',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // حقل البحث
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'أدخل كود المنتج أو الباركود',
              hintStyle: TextStyle(color: AppColors.textSecondary),
              prefixIcon: const Icon(
                Icons.qr_code_scanner,
                color: AppColors.goldenNeon,
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search, color: AppColors.goldenNeon),
                onPressed: () => _searchProduct(context),
              ),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            onSubmitted: (_) => _searchProduct(context),
          ),

          const SizedBox(height: 12),

          // أزرار سريعة
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openBarcodeScanner(context),
                  icon: const Icon(Icons.qr_code_scanner, size: 18),
                  label: const Text('مسح باركود'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.goldenNeon,
                    side: BorderSide(
                      color: AppColors.goldenNeon.withOpacity(0.5),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openProductList(context),
                  icon: const Icon(Icons.list_alt, size: 18),
                  label: const Text('قائمة المنتجات'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.goldenNeon,
                    side: BorderSide(
                      color: AppColors.goldenNeon.withOpacity(0.5),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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

  void _searchProduct(BuildContext context) {
    final code = _searchController.text.trim();
    if (code.isEmpty) {
      _showError(context, 'الرجاء إدخال كود المنتج');
      return;
    }

    final cubit = context.read<GoldSaleCubit>();
    cubit.addProductByCode(code);
    _searchController.clear();
  }

  void _openBarcodeScanner(BuildContext context) async {
    // عرض dialog للسكانر
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _BarcodeScannerDialog(),
    );

    if (result != null && result.isNotEmpty) {
      // البحث بالباركود
      final cubit = context.read<GoldSaleCubit>();
      await cubit.addProductByBarcode(result);
    }
  }

  void _openProductList(BuildContext context) {
    // TODO: فتح قائمة المنتجات
    _showError(context, 'قائمة المنتجات قيد التطوير');
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white),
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

/// Dialog لمسح الباركود (Mock Scanner)
class _BarcodeScannerDialog extends StatefulWidget {
  @override
  State<_BarcodeScannerDialog> createState() => _BarcodeScannerDialogState();
}

class _BarcodeScannerDialogState extends State<_BarcodeScannerDialog> {
  bool _isScanning = false;
  String? _scannedCode;

  // قائمة باركودات تجريبية للاختبار
  final List<String> _mockBarcodes = [
    '1234567890123', // RING-001
    '1234567890124', // RING-002
    '1234567890125', // RING-003
    '1234567890128', // CHAIN-001
    '1234567890129', // CHAIN-002
    '1234567890132', // BRAC-001
    '1234567890136', // EARR-001
    '1234567890143', // SET-001
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.goldenNeon.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner,
                    color: AppColors.goldenNeon,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'مسح الباركود',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Scanner Area
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isScanning
                      ? AppColors.goldenNeon
                      : AppColors.goldenNeon.withOpacity(0.3),
                  width: 3,
                ),
              ),
              child: _buildScannerContent(),
            ),

            const SizedBox(height: 20),

            // Info Text
            Text(
              _isScanning
                  ? 'جارٍ المسح... وجّه الكاميرا نحو الباركود'
                  : 'اضغط على زر "بدء المسح" لفتح الكاميرا',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // Action Buttons
            if (!_isScanning && _scannedCode == null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _startScanning,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('بدء المسح'),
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

            if (_scannedCode != null)
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.successDark.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.successLight.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.successLight,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'تم المسح بنجاح',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الباركود: $_scannedCode',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _scannedCode = null;
                              _isScanning = false;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.goldenNeon,
                            side: const BorderSide(color: AppColors.goldenNeon),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('مسح مرة أخرى'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, _scannedCode),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.goldenNeon,
                            foregroundColor: AppColors.card,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('إضافة المنتج'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerContent() {
    if (_isScanning) {
      return Stack(
        alignment: Alignment.center,
        children: [
          // خطوط المسح المتحركة
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeInOut,
              child: CustomPaint(
                painter: _ScannerLinePainter(),
              ),
            ),
          ),
          // Loading indicator
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                color: AppColors.goldenNeon,
                strokeWidth: 3,
              ),
              const SizedBox(height: 16),
              const Text(
                'جارٍ البحث عن الباركود...',
                style: TextStyle(
                  color: AppColors.goldenNeon,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (_scannedCode != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.qr_code_2,
              size: 100,
              color: AppColors.successLight,
            ),
            const SizedBox(height: 16),
            const Text(
              'تم المسح',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.successLight,
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.qr_code_scanner,
            size: 100,
            color: AppColors.goldenNeon.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'جاهز للمسح',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _startScanning() async {
    setState(() => _isScanning = true);

    // محاكاة عملية المسح (2-3 ثواني)
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    // اختيار باركود عشوائي من القائمة
    final randomIndex = DateTime.now().millisecondsSinceEpoch % _mockBarcodes.length;
    final scannedBarcode = _mockBarcodes[randomIndex];

    setState(() {
      _isScanning = false;
      _scannedCode = scannedBarcode;
    });
  }
}

/// رسام خطوط المسح المتحركة
class _ScannerLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.goldenNeon.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // رسم الزوايا الأربع
    final cornerLength = 40.0;
    final corners = [
      // Top-left
      [Offset(0, cornerLength), Offset(0, 0), Offset(cornerLength, 0)],
      // Top-right
      [Offset(size.width - cornerLength, 0), Offset(size.width, 0), Offset(size.width, cornerLength)],
      // Bottom-right
      [Offset(size.width, size.height - cornerLength), Offset(size.width, size.height), Offset(size.width - cornerLength, size.height)],
      // Bottom-left
      [Offset(cornerLength, size.height), Offset(0, size.height), Offset(0, size.height - cornerLength)],
    ];

    for (final corner in corners) {
      final path = Path()
        ..moveTo(corner[0].dx, corner[0].dy)
        ..lineTo(corner[1].dx, corner[1].dy)
        ..lineTo(corner[2].dx, corner[2].dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

